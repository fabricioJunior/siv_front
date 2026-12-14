import 'package:idb_shim/idb_shim.dart';

import '../hive/hive_dto.dart';
import '../hive/storage_entity.dart';
import '../i_local_data_source.dart';

/// Contraparte de `HiveLocalDataSourceBase` pro engine IndexedDB (web).
/// Mesmo contrato ([ILocalDataSource]), mesma chave (`dataBaseId` de
/// [HiveDto]) -- só troca `Box<Dto>` por um object store versionado (ver
/// `indexeddb_schema.dart`). `fetchWhere` continua full-scan (igual Hive
/// hoje); use [fetchByIndex] nos campos declarados com índice no schema
/// pra busca O(log n) de verdade, sem carregar a store inteira em memória.
abstract class IndexedDbLocalDataSourceBase<Dto extends HiveDto, E>
    implements ILocalDataSource<Dto> {
  IndexedDbLocalDataSourceBase({
    required this.getDb,
    required this.storeName,
    required this.fromStorage,
  });

  final Future<Database> Function() getDb;
  final String storeName;
  final Dto Function(Map<String, dynamic>) fromStorage;

  @override
  Future<void> put(dynamic dto) async {
    final entity = dto is Dto ? dto : toDto(dto);
    final db = await getDb();
    final txn = db.transaction(storeName, idbModeReadWrite);
    await txn.objectStore(storeName).put(
          (entity as StorageEntity).storageProperties,
          entity.dataBaseId,
        );
    await txn.completed;
  }

  // Lotes menores + retry: uma transação com 1000+ registros (mais índices
  // multiEntry) pode estourar o backend do browser ("UnknownError: An internal
  // error was encountered in the Indexed Database server", visto no Chrome com
  // pouco disco/memória). Lote pequeno reduz o pico; retry reabre a conexão.
  // ponytail: 2 retries fixos, sem backoff exponencial; se persistir (disco
  // cheio/banco corrompido) o erro sobe e o usuário precisa limpar dados do site.
  static const _tamanhoLote = 200;
  static const _tentativas = 3;

  @override
  Future<void> putAll(Iterable<dynamic> entities) async {
    final dtos = (entities is! Iterable<Dto>
            ? entities.map((e) => toDto(e))
            : entities)
        .toList();
    for (var i = 0; i < dtos.length; i += _tamanhoLote) {
      final fim = i + _tamanhoLote < dtos.length ? i + _tamanhoLote : dtos.length;
      final lote = dtos.sublist(i, fim);
      for (var tentativa = 1;; tentativa++) {
        try {
          await _gravarLote(lote);
          break;
        } catch (_) {
          if (tentativa >= _tentativas) rethrow;
          await Future<void>.delayed(Duration(milliseconds: 300 * tentativa));
        }
      }
    }
  }

  Future<void> _gravarLote(List<Dto> lote) async {
    final db = await getDb();
    final txn = db.transaction(storeName, idbModeReadWrite);
    final store = txn.objectStore(storeName);
    for (final dto in lote) {
      await store.put((dto as StorageEntity).storageProperties, dto.dataBaseId);
    }
    await txn.completed;
  }

  // Safari/iOS lança "UnknownError: internal error ... Indexed Database server"
  // (e mata a aba por memória) com milhares de requests pendentes na mesma
  // transação -- prefixo curto na busca de produtos casa milhares de ids.
  // Dispara em lotes sequenciais de 100 dentro da mesma transação.
  static const _tamanhoLoteLeitura = 100;

  Iterable<List<T>> _lotes<T>(List<T> itens) sync* {
    for (var i = 0; i < itens.length; i += _tamanhoLoteLeitura) {
      final fim = i + _tamanhoLoteLeitura;
      yield itens.sublist(i, fim < itens.length ? fim : itens.length);
    }
  }

  @override
  Future<Dto?> fetchById(int id) async {
    final db = await getDb();
    final txn = db.transaction(storeName, idbModeReadOnly);
    final raw = await txn.objectStore(storeName).getObject(id);
    await txn.completed;
    return raw == null ? null : fromStorage(Map<String, dynamic>.from(raw as Map));
  }

  @override
  Future<Iterable<Dto>> fetchAll() async {
    final db = await getDb();
    final txn = db.transaction(storeName, idbModeReadOnly);
    final raws = await txn.objectStore(storeName).getAll();
    await txn.completed;
    return raws.map((raw) => fromStorage(Map<String, dynamic>.from(raw as Map)));
  }

  @override
  Future<Iterable<Dto>> fetchWhere(bool Function(Dto) predicate) async {
    return (await fetchAll()).where(predicate);
  }

  /// Busca via índice nativo do browser (declarado em `indexeddb_schema.dart`
  /// pro [storeName]) -- não carrega a store inteira, sem estrutura de
  /// índice mantida pela app.
  Future<Iterable<Dto>> fetchByIndex(String indexName, Object value) async {
    final db = await getDb();
    final txn = db.transaction(storeName, idbModeReadOnly);
    final raws = await txn.objectStore(storeName).index(indexName).getAll(value);
    await txn.completed;
    return raws.map((raw) => fromStorage(Map<String, dynamic>.from(raw as Map)));
  }

  /// Busca vários ids numa transação SÓ -- `Future.wait(ids.map(fetchById))`
  /// abre uma transação POR id, e cada transação IndexedDB tem overhead real
  /// no browser (isolamento JS↔engine nativa, bem mais caro que Isar).
  /// Pra uma busca com dezenas de resultados isso vira dezenas de round-trips
  /// separados -- usa isso sempre que tiver mais de um id pra buscar de uma
  /// vez (ex: materializar candidatos já restritos por índice).
  Future<Iterable<Dto>> fetchManyByIds(Iterable<int> ids) async {
    final db = await getDb();
    final txn = db.transaction(storeName, idbModeReadOnly);
    final store = txn.objectStore(storeName);
    final raws = <Object?>[];
    for (final lote in _lotes(ids.toList())) {
      raws.addAll(await Future.wait(lote.map((id) => store.getObject(id))));
    }
    await txn.completed;
    return raws
        .whereType<Object>()
        .map((raw) => fromStorage(Map<String, dynamic>.from(raw as Map)));
  }

  /// Mesma ideia de [fetchManyByIds], mas contra um índice em vez da chave
  /// primária -- 1 transação, N `getAll(value)` concorrentes dentro dela.
  /// Retorna achatado (não agrupado por valor); quem chama agrupa se
  /// precisar (ex: por produtoId).
  Future<Iterable<Dto>> fetchManyByIndexValues(
    String indexName,
    Iterable<Object> values,
  ) async {
    final db = await getDb();
    final txn = db.transaction(storeName, idbModeReadOnly);
    final index = txn.objectStore(storeName).index(indexName);
    final results = <List<Object>>[];
    for (final lote in _lotes(values.toList())) {
      results.addAll(await Future.wait(lote.map((v) => index.getAll(v))));
    }
    await txn.completed;
    return results
        .expand((raws) => raws)
        .map((raw) => fromStorage(Map<String, dynamic>.from(raw as Map)));
  }

  /// Mesma ideia de [fetchByIndex], mas com um [KeyRange] -- usado pra busca
  /// por prefixo (`KeyRange.bound(termo, '$termo￿')`) num índice
  /// multiEntry, sem carregar a store inteira.
  Future<Iterable<Dto>> fetchByIndexRange(
    String indexName,
    KeyRange range,
  ) async {
    final db = await getDb();
    final txn = db.transaction(storeName, idbModeReadOnly);
    final raws = await txn.objectStore(storeName).index(indexName).getAll(range);
    await txn.completed;
    return raws.map((raw) => fromStorage(Map<String, dynamic>.from(raw as Map)));
  }

  Future<void> deleteById(int id) async {
    final db = await getDb();
    final txn = db.transaction(storeName, idbModeReadWrite);
    await txn.objectStore(storeName).delete(id);
    await txn.completed;
  }

  Future<void> deleteWhere(bool Function(Dto) predicate) async {
    final toDelete = await fetchWhere(predicate);
    for (final item in toDelete) {
      await deleteById(item.dataBaseId);
    }
  }

  @override
  Future<void> deleteAll() async {
    final db = await getDb();
    final txn = db.transaction(storeName, idbModeReadWrite);
    await txn.objectStore(storeName).clear();
    await txn.completed;
  }

  Dto toDto(E entity);
}
