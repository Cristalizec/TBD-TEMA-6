-- Ejecutar en SQL Editor local, DESPUÉS de crear las cuentas demo.
-- Prueba el checkout real con el rol cliente. ROLLBACK conserva los datos iniciales.
begin;
select set_config('request.jwt.claim.sub',(select id::text from auth.users where email='cliente@ferropro.test'),true);
set local role authenticated;
delete from public.carrito where cliente_id=auth.uid();
insert into public.carrito(cliente_id,producto_id,cantidad)
select auth.uid(),id,2 from public.productos where codigo='FP-005' and stock>=2;
select id,codigo,stock as stock_antes from public.productos where codigo='FP-005';
select public.comprar_carrito() as pedido_creado;
select id,codigo,stock as stock_despues from public.productos where codigo='FP-005';
select * from public.pedidos where cliente_id=auth.uid() order by id desc limit 1;
select * from public.detalle_pedido where pedido_id=(select max(id) from public.pedidos where cliente_id=auth.uid());
rollback;
