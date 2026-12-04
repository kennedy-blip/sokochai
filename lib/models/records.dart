class GrowerRecord { const GrowerRecord({required this.number,required this.name,required this.center, this.plotNote='' }); final String number,name,center,plotNote; }
class DeliveryRecord { const DeliveryRecord({required this.grossKg,required this.tareKg,required this.deductionPercent,required this.netKg,required this.grade}); final double grossKg,tareKg,deductionPercent,netKg; final String grade; }
class DispatchRecord { const DispatchRecord({required this.reference,required this.sentKg,required this.receivedKg,required this.status}); final String reference,status; final double sentKg,receivedKg; }
class AdvanceRecord { const AdvanceRecord({required this.growerNumber,required this.kind,required this.amount}); final String growerNumber,kind; final double amount; }
