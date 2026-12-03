import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';

typedef RowData = Map<String, dynamic>;
final db = Supabase.instance.client;
String get uid => db.auth.currentUser!.id;
List<RowData> rows(dynamic value) => (value as List).map((e) => Map<String,dynamic>.from(e as Map)).toList();
num number(dynamic v) => v is num ? v : num.tryParse('$v') ?? 0;
String money(dynamic v) => '\$${number(v).toStringAsFixed(2)}';
String errorText(Object e) => e is PostgrestException ? e.message : e is AuthException ? e.message : e.toString();

class Store {
  static Future<RowData> profile() async => Map<String,dynamic>.from(await db.from('perfiles').select().eq('id',uid).single());
  static Future<List<RowData>> categories() async => rows(await db.from('categorias').select().order('nombre'));
  static Future<List<RowData>> products({bool admin=false}) async {
    final query=db.from('productos').select(admin?'*,categorias(nombre),costos_producto(precio_compra)':'*,categorias(nombre)');
    return rows(await (admin?query:query.eq('activo',true)).order('nombre'));
  }
  static Future<List<RowData>> cart() async => rows(await db.from('carrito').select('*,productos(*)').eq('cliente_id',uid).order('producto_id'));
  static Future<Set<int>> favorites() async => rows(await db.from('favoritos').select('producto_id').eq('cliente_id',uid)).map((e)=>number(e['producto_id']).toInt()).toSet();
  static Future<void> favorite(int id,bool add) async {
    if(add) { await db.from('favoritos').upsert({'cliente_id':uid,'producto_id':id},ignoreDuplicates:true); }
    else { await db.from('favoritos').delete().eq('cliente_id',uid).eq('producto_id',id); }
  }
  static Future<void> setCart(int id,int quantity) async {
    if(quantity<=0) { await db.from('carrito').delete().eq('cliente_id',uid).eq('producto_id',id); }
    else { await db.from('carrito').upsert({'cliente_id':uid,'producto_id':id,'cantidad':quantity}); }
  }
  static Future<void> addCart(RowData p,int quantity) async {
    final existing=await db.from('carrito').select('cantidad').eq('cliente_id',uid).eq('producto_id',p['id']).maybeSingle();
    final next=number(existing?['cantidad']).toInt()+quantity;
    if(next>number(p['stock'])) throw Exception('No hay suficientes existencias.');
    await setCart(number(p['id']).toInt(),next);
  }
  static Future<int> checkout() async => number(await db.rpc('comprar_carrito')).toInt();
  static Future<List<RowData>> orders({bool admin=false}) async {
    final q=db.from('pedidos').select('*,perfiles(nombre),detalle_pedido(*)');
    return rows(await (admin?q:q.eq('cliente_id',uid)).order('fecha',ascending:false));
  }
  static Future<List<RowData>> movements() async => rows(await db.from('movimientos_inventario').select().order('fecha',ascending:false).limit(100));
  static Future<List<RowData>> clients() async => rows(await db.from('perfiles').select().eq('rol','cliente').order('nombre'));
  static Future<RowData> summary() async => Map<String,dynamic>.from(await db.rpc('resumen_admin') as Map);
  static Future<String> upload(XFile file) async {
    final ext=file.name.split('.').last.toLowerCase();
    if(!['jpg','jpeg','png','webp'].contains(ext)) throw Exception('Selecciona JPG, PNG o WebP.');
    final bytes=await file.readAsBytes();
    if(bytes.length>5*1024*1024) throw Exception('La imagen supera 5 MB.');
    final path='$uid/${DateTime.now().microsecondsSinceEpoch}.$ext';
    await db.storage.from('productos').uploadBinary(path,bytes,fileOptions: FileOptions(contentType: ext=='png'?'image/png':ext=='webp'?'image/webp':'image/jpeg'));
    return 'storage:$path';
  }
  static String photoUrl(String image) => db.storage.from('productos').getPublicUrl(image.substring(8));
}
