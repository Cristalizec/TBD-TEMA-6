-- Datos ficticios de demostración (MXN).
insert into public.categorias(id,nombre) values
(1,'Herramientas eléctricas'),
(2,'Herramientas manuales'),
(3,'Plomería'),
(4,'Electricidad'),
(5,'Pinturas'),
(6,'Tornillería'),
(7,'Seguridad industrial') on conflict do nothing;
select setval('public.categorias_id_seq', (select max(id) from public.categorias));
insert into public.productos(categoria_id,codigo,nombre,descripcion,marca,precio_venta,stock,stock_minimo,unidad_medida,imagen) values
(1,'FP-001','Taladro inalámbrico 20 V','Taladro con batería recargable y mandril ajustable.','FerroPro',1450,15,5,'pieza','asset:assets/products/taladro.jpg'),
(1,'FP-002','Esmeriladora angular 4 1/2”','Herramienta para corte y desbaste de metal.','FerroPro',1190,12,5,'pieza','asset:assets/products/esmeriladora.jpg'),
(1,'FP-003','Sierra circular 7 1/4”','Sierra portátil para cortes rectos en madera.','FerroPro',1890,8,5,'pieza','asset:assets/products/sierra.jpg'),
(1,'FP-004','Lijadora orbital','Lijado de superficies de madera y acabados.','FerroPro',890,10,5,'pieza','asset:assets/products/lijadora.jpg'),
(2,'FP-005','Martillo de uña 16 oz','Cabeza de acero y mango ergonómico.','FerroPro',189,25,5,'pieza','asset:assets/products/martillo.jpg'),
(2,'FP-006','Llave ajustable 10”','Llave de acero con mordaza ajustable.','FerroPro',245,18,5,'pieza','asset:assets/products/llave.jpg'),
(2,'FP-007','Pinzas universales 8”','Pinzas de uso general con mango aislante de agarre.','FerroPro',165,22,5,'pieza','asset:assets/products/pinzas.jpg'),
(2,'FP-008','Juego de desarmadores 5 piezas','Puntas planas y de cruz para mantenimiento.','FerroPro',280,14,5,'pieza','asset:assets/products/desarmadores.jpg'),
(2,'FP-009','Flexómetro 5 m','Cinta métrica retráctil con seguro.','FerroPro',125,30,5,'pieza','asset:assets/products/flexometro.jpg'),
(2,'FP-010','Nivel de aluminio 24”','Nivel de burbuja para verificar horizontalidad y verticalidad.','FerroPro',220,12,5,'pieza','asset:assets/products/nivel.jpg'),
(3,'FP-011','Codo PVC 90°','Conexión para instalaciones hidráulicas de PVC.','FerroPro',18,60,5,'pieza','asset:assets/products/codo.jpg'),
(3,'FP-012','Válvula de esfera de latón','Válvula manual con palanca de cierre.','FerroPro',145,20,5,'pieza','asset:assets/products/valvula.jpg'),
(4,'FP-013','Rollo de cable eléctrico','Rollo de cable para instalaciones eléctricas.','FerroPro',680,9,5,'pieza','asset:assets/products/cable.jpg'),
(4,'FP-014','Contacto doble','Tomacorriente doble con placa blanca.','FerroPro',85,34,5,'pieza','asset:assets/products/contacto.jpg'),
(5,'FP-015','Pintura vinílica 19 L','Pintura blanca para superficies interiores.','FerroPro',950,7,5,'pieza','asset:assets/products/pintura.jpg'),
(5,'FP-016','Rodillo para pintura','Rodillo de aplicación con mango ergonómico.','FerroPro',110,26,5,'pieza','asset:assets/products/rodillo.jpg'),
(6,'FP-017','Caja de tornillos galvanizados','Tornillos de acero galvanizado para fijación.','FerroPro',95,40,5,'caja','asset:assets/products/tornillos.jpg'),
(6,'FP-018','Caja de clavos de acero','Clavos de acero para trabajos de carpintería.','FerroPro',65,45,5,'caja','asset:assets/products/clavos.jpg'),
(7,'FP-019','Casco de seguridad amarillo','Casco de protección para trabajos de construcción.','FerroPro',195,4,5,'pieza','asset:assets/products/casco.jpg'),
(7,'FP-020','Guantes de trabajo','Par de guantes con recubrimiento de agarre.','FerroPro',135,3,5,'par','asset:assets/products/guantes.jpg') on conflict(codigo) do nothing;
insert into public.costos_producto(producto_id,precio_compra) select p.id,v.costo from public.productos p join (values ('FP-001',950),('FP-002',760),('FP-003',1280),('FP-004',530),('FP-005',105),('FP-006',135),('FP-007',92),('FP-008',160),('FP-009',65),('FP-010',125),('FP-011',8),('FP-012',80),('FP-013',430),('FP-014',45),('FP-015',580),('FP-016',55),('FP-017',48),('FP-018',32),('FP-019',110),('FP-020',68)) v(codigo,costo) on v.codigo=p.codigo on conflict do nothing;
