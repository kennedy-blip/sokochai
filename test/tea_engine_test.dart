import 'package:flutter_test/flutter_test.dart';
import 'package:sokochai/tea/leaf_engine.dart';
void main() {
 test('leaf tare and percentage deductions calculate net payable kg', () {
  final r=LeafEngine.calculate(grossKg:50,tareKg:1,deductionPercent:4,ratePerKg:25);
  expect(r.netKg,closeTo(47.04,0.001));
  expect(r.payable,closeTo(1176,0.001));
 });
 test('factory shrinkage reconciles dispatch and receipt', () {
  expect(DispatchEngine.shrinkage(1000,980),2);
 });
 test('invalid weights are rejected', () {
  expect(()=>LeafEngine.calculate(grossKg:10,tareKg:11,deductionPercent:2,ratePerKg:25),throwsArgumentError);
 });
}
