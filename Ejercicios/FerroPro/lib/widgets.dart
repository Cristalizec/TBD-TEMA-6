import 'package:flutter/material.dart';
import 'data.dart';

void notice(BuildContext c,String message,{bool bad=false})=>ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text(message),backgroundColor:bad?Theme.of(c).colorScheme.error:null,behavior:SnackBarBehavior.floating));
class BrandMark extends StatelessWidget {
  final bool compact;const BrandMark({super.key,this.compact=false});
  @override Widget build(BuildContext context)=>Row(mainAxisSize:MainAxisSize.min,children:[Container(width:compact?36:60,height:compact?36:60,decoration:BoxDecoration(color:const Color(0xFFF47720),borderRadius:BorderRadius.circular(14)),child:Icon(Icons.handyman_rounded,color:const Color(0xFF202227),size:compact?24:36)),const SizedBox(width:10),Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('FERROPRO',style:TextStyle(fontWeight:FontWeight.w900,fontSize:compact?20:30,letterSpacing:1)),if(!compact)const Text('HERRAMIENTAS • CONSTRUCCIÓN',style:TextStyle(fontSize:10,letterSpacing:1.2))])]);
}
class ProductPhoto extends StatelessWidget {
  final String image;final BoxFit fit;const ProductPhoto(this.image,{super.key,this.fit=BoxFit.cover});
  @override Widget build(BuildContext context){
    Widget fallback()=>Container(color:Theme.of(context).colorScheme.surfaceContainerHighest,alignment:Alignment.center,child:const Icon(Icons.handyman_outlined,size:36));
    if(image.startsWith('asset:'))return Image.asset(image.substring(6),fit:fit,width:double.infinity,height:double.infinity,errorBuilder:(_,__,___)=>fallback());
    if(image.startsWith('storage:'))return Image.network(Store.photoUrl(image),fit:fit,width:double.infinity,height:double.infinity,errorBuilder:(_,__,___)=>fallback());
    return fallback();
  }
}
class ErrorPanel extends StatelessWidget {
  final Object error;final VoidCallback retry;final Widget? extra;const ErrorPanel({super.key,required this.error,required this.retry,this.extra});
  @override Widget build(BuildContext context)=>Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.cloud_off,size:46),const SizedBox(height:12),Text(errorText(error),textAlign:TextAlign.center),const SizedBox(height:12),OutlinedButton(onPressed:retry,child:const Text('Reintentar')),if(extra!=null)extra!])));
}
class EmptyPanel extends StatelessWidget {
  final IconData icon;final String title;final String subtitle;const EmptyPanel(this.icon,this.title,this.subtitle,{super.key});
  @override Widget build(BuildContext context)=>Center(child:Padding(padding:const EdgeInsets.all(26),child:Column(mainAxisSize:MainAxisSize.min,children:[Icon(icon,size:48,color:Theme.of(context).colorScheme.primary),const SizedBox(height:12),Text(title,style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:6),Text(subtitle,textAlign:TextAlign.center)])));
}
class SectionTitle extends StatelessWidget {
  final String title,subtitle;const SectionTitle(this.title,this.subtitle,{super.key});
  @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.only(bottom:16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.w800)),const SizedBox(height:4),Text(subtitle,style:Theme.of(context).textTheme.bodyMedium)]));
}
class StatusChip extends StatelessWidget {
 final String value;const StatusChip(this.value,{super.key});
 @override Widget build(BuildContext context){final color=value=='entregado'||value=='listo'?Colors.green:value=='cancelado'||value=='Agotado'?Colors.red:Colors.orange.shade800;return Container(padding:const EdgeInsets.symmetric(horizontal:9,vertical:5),decoration:BoxDecoration(color:color.withOpacity(.13),borderRadius:BorderRadius.circular(20)),child:Text(value,style:TextStyle(color:Theme.of(context).brightness==Brightness.dark?Theme.of(context).colorScheme.onSurface:color,fontSize:11,fontWeight:FontWeight.w700)));}
}
class ProfilePage extends StatefulWidget {
 final RowData profile;final VoidCallback toggle;final bool dark;const ProfilePage({super.key,required this.profile,required this.toggle,required this.dark});
 @override State<ProfilePage> createState()=>_ProfilePageState();
}
class _ProfilePageState extends State<ProfilePage>{
 late final TextEditingController name=TextEditingController(text:'${widget.profile['nombre']}');bool busy=false;
 @override void dispose(){name.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(16),children:[const SectionTitle('Mi cuenta','Preferencias y datos de acceso'),Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[const CircleAvatar(radius:30,child:Icon(Icons.person,size:32)),const SizedBox(height:14),Text(db.auth.currentUser?.email??'',textAlign:TextAlign.center),Text(widget.profile['rol']=='admin'?'Administrador':'Cliente',textAlign:TextAlign.center),const SizedBox(height:20),TextField(controller:name,decoration:const InputDecoration(labelText:'Nombre')),const SizedBox(height:12),FilledButton(onPressed:busy?null:()async{if(name.text.trim().isEmpty)return;setState(()=>busy=true);try{await db.from('perfiles').update({'nombre':name.text.trim()}).eq('id',uid);widget.profile['nombre']=name.text.trim();if(mounted)notice(context,'Perfil actualizado');}catch(e){if(mounted)notice(context,errorText(e),bad:true);}finally{if(mounted)setState(()=>busy=false);}},child:const Text('Guardar cambios'))]))),SwitchListTile(title:const Text('Modo oscuro'),value:widget.dark,onChanged:(_)=>widget.toggle(),secondary:const Icon(Icons.dark_mode_outlined)),const ListTile(leading:Icon(Icons.storage),title:Text('Base de datos local'),subtitle:Text('Supabase • PostgreSQL')),OutlinedButton.icon(onPressed:()=>db.auth.signOut(),icon:const Icon(Icons.logout),label:const Text('Cerrar sesión'))]);
}
