import 'package:flutter_test/flutter_test.dart';
import 'package:ferropro/data.dart';
void main(){
  test('Convierte importes de PostgreSQL y presenta MXN',(){expect(number('1450.50'),1450.5);expect(money(189),r'$189.00');expect(number(null),0);});
  test('Normaliza respuestas de consulta',(){expect(rows([{'id':1,'nombre':'Martillo'}]).first['nombre'],'Martillo');});
}
