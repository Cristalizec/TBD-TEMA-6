import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'data.dart';
import 'admin.dart';
import 'shop.dart';
import 'widgets.dart';

class FerroApp extends StatefulWidget {
  const FerroApp({super.key});
  @override State<FerroApp> createState()=>_FerroAppState();
}
class _FerroAppState extends State<FerroApp> {
  bool dark=false;
  ThemeData theme(Brightness b) {
    final scheme=ColorScheme.fromSeed(seedColor:const Color(0xFFE65D13),brightness:b);
    return ThemeData(useMaterial3:true,colorScheme:scheme,scaffoldBackgroundColor:b==Brightness.light?const Color(0xFFF5F5F2):const Color(0xFF17191D),appBarTheme:const AppBarTheme(centerTitle:false),inputDecorationTheme:InputDecorationTheme(filled:true,border:OutlineInputBorder(borderRadius:BorderRadius.circular(14),borderSide:BorderSide.none)),filledButtonTheme:FilledButtonThemeData(style:FilledButton.styleFrom(padding:const EdgeInsets.symmetric(vertical:15,horizontal:20),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14)))));
  }
  @override Widget build(BuildContext context)=>MaterialApp(debugShowCheckedModeBanner:false,title:'FerroPro',theme:theme(Brightness.light),darkTheme:theme(Brightness.dark),themeMode:dark?ThemeMode.dark:ThemeMode.light,home:Gate(toggle:()=>setState(()=>dark=!dark),dark:dark));
}
class Gate extends StatefulWidget {
  final VoidCallback toggle; final bool dark;
  const Gate({super.key,required this.toggle,required this.dark});
  @override State<Gate> createState()=>_GateState();
}
class _GateState extends State<Gate> {
  late StreamSubscription<AuthState> sub;
  Future<RowData>? profile;
  String? user;
  @override void initState(){super.initState(); sync(); sub=db.auth.onAuthStateChange.listen((_) {if(mounted&&user!=db.auth.currentUser?.id) setState(sync);});}
  void sync(){user=db.auth.currentUser?.id;profile=user==null?null:Store.profile();}
  @override void dispose(){sub.cancel();super.dispose();}
  @override Widget build(BuildContext context){
    if(user==null)return const AuthPage();
    return FutureBuilder<RowData>(future:profile,builder:(c,s){
      if(s.hasError)return Scaffold(body:ErrorPanel(error:s.error!,retry:()=>setState(sync),extra:TextButton(onPressed:()=>db.auth.signOut(),child:const Text('Cerrar sesión'))));
      if(!s.hasData)return const Scaffold(body:Center(child:CircularProgressIndicator()));
      return s.data!['rol']=='admin'?AdminHome(key:ValueKey(user),profile:s.data!,toggle:widget.toggle,dark:widget.dark):ShopHome(key:ValueKey(user),profile:s.data!,toggle:widget.toggle,dark:widget.dark);
    });
  }
}
class AuthPage extends StatefulWidget {
  const AuthPage({super.key});
  @override State<AuthPage> createState()=>_AuthPageState();
}
class _AuthPageState extends State<AuthPage>{
  final form=GlobalKey<FormState>(); final email=TextEditingController();final pass=TextEditingController();final name=TextEditingController();
  bool register=false,busy=false,hidden=true;
  @override void dispose(){email.dispose();pass.dispose();name.dispose();super.dispose();}
  Future<void> submit() async {
    if(!form.currentState!.validate())return;setState(()=>busy=true);
    try{
      if(register){final result=await db.auth.signUp(email:email.text.trim(),password:pass.text,data:{'nombre':name.text.trim()});if(mounted&&result.session==null){notice(context,'Cuenta creada. Revisa el correo local en Mailpit o desactiva la confirmación en configuración de desarrollo.');setState(()=>register=false);}}
      else {await db.auth.signInWithPassword(email:email.text.trim(),password:pass.text);}
    }catch(e){if(mounted)notice(context,errorText(e),bad:true);}finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context)=>Scaffold(body:SafeArea(child:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(24),child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:460),child:Form(key:form,child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    const BrandMark(),const SizedBox(height:28),Text(register?'Crea tu cuenta':'Bienvenido de nuevo',style:Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.w800)),const SizedBox(height:8),Text(register?'Tu próxima obra empieza aquí.':'Inventario, herramientas y pedidos en un solo lugar.'),const SizedBox(height:24),
    if(register)...[TextFormField(controller:name,decoration:const InputDecoration(labelText:'Nombre completo',prefixIcon:Icon(Icons.person_outline)),validator:(v)=>v==null||v.trim().isEmpty?'Escribe tu nombre':null),const SizedBox(height:12)],
    TextFormField(controller:email,keyboardType:TextInputType.emailAddress,decoration:const InputDecoration(labelText:'Correo electrónico',prefixIcon:Icon(Icons.mail_outline)),validator:(v)=>v==null||!v.contains('@')?'Correo inválido':null),const SizedBox(height:12),
    TextFormField(controller:pass,obscureText:hidden,decoration:InputDecoration(labelText:'Contraseña',prefixIcon:const Icon(Icons.lock_outline),suffixIcon:IconButton(onPressed:()=>setState(()=>hidden=!hidden),icon:Icon(hidden?Icons.visibility_outlined:Icons.visibility_off_outlined))),validator:(v)=>v==null||v.length<6?'Mínimo 6 caracteres':null),const SizedBox(height:20),FilledButton(onPressed:busy?null:submit,child:Text(busy?'Conectando...':register?'Registrarme':'Iniciar sesión')),TextButton(onPressed:busy?null:()=>setState(()=>register=!register),child:Text(register?'Ya tengo cuenta':'Crear una cuenta')),const SizedBox(height:16),const Row(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(Icons.dns_outlined,size:16),SizedBox(width:6),Text('Servidor Supabase local')])
  ])))))));
}
