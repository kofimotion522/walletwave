import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:convert';
import 'dart:typed_data';
import '../providers/transaction_provider.dart';

String money(double n) => NumberFormat.currency(locale:'en_IN',symbol:'₹',decimalDigits:2).format(n);
class BudgetPanel extends StatelessWidget {
  const BudgetPanel({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<TransactionProvider>();
    final ratio = p.budget > 0 ? p.expenses/p.budget : 0.0;
    final warning = ratio > .8;
    final color = warning ? Theme.of(context).colorScheme.error : Theme.of(context).colorScheme.primary;
    return Card(child: Padding(padding: const EdgeInsets.all(16),child: Column(crossAxisAlignment: CrossAxisAlignment.stretch,children:[
      Row(children:[const Expanded(child: Text('Monthly budget',style: TextStyle(fontSize:20,fontWeight:FontWeight.bold))),TextButton(onPressed:p.saving?null:() async {
        String input = p.budget > 0 ? p.budget.toStringAsFixed(2) : '';
        final value = await showDialog<double>(context:context,builder:(ctx)=> AlertDialog(title:const Text('Set monthly budget (₹)'),content:TextFormField(initialValue:input,keyboardType:const TextInputType.numberWithOptions(decimal:true),onChanged:(v)=>input=v),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel')),TextButton(onPressed:(){final n=double.tryParse(input); if(n!=null && n.isFinite && n>=0) {Navigator.pop(ctx,n);} else {ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Enter a valid non-negative amount.')));}},child:const Text('Save'))]));
        if(value!=null && context.mounted){final ok=await p.setBudget(value); if(!ok && context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Could not save budget.')));}
      },child:const Text('Set budget'))]),
      Text('${money(p.expenses)} spent / ${p.budget>0?money(p.budget):"Not set"}'),const SizedBox(height:10),
      LinearProgressIndicator(value:ratio.clamp(0.0,1.0).toDouble(),color:color,minHeight:10),const SizedBox(height:8),
      Text(p.budget<=0?'Set a budget to track your spending.': '${(ratio*100).toStringAsFixed(1)}% used · ${money((p.budget-p.expenses).clamp(0.0,p.budget).toDouble())} remaining'),
      if(warning) Text(ratio>1?'Warning: Monthly budget exceeded!':'Warning: Spending is over 80% of your budget.',style:TextStyle(color:color,fontWeight:FontWeight.bold)),
    ])));
  }
}
class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});
  static const colors=[Colors.teal,Colors.orange,Colors.indigo,Colors.pink,Colors.blue,Colors.purple,Colors.brown,Colors.green];
  @override
  Widget build(BuildContext context){
    final p=context.watch<TransactionProvider>(); final entries=p.spending.entries.toList()..sort((a,b)=>b.value.compareTo(a.value));
    return Scaffold(appBar:AppBar(title:const Text('Spending insights')),body:SafeArea(child:ListView(padding:const EdgeInsets.all(16),children:[
      Row(children:[IconButton(onPressed:()=>p.selectMonth(DateTime(p.month.year,p.month.month-1)),icon:const Icon(Icons.chevron_left)),Expanded(child:Text(DateFormat('MMMM yyyy').format(p.month),textAlign:TextAlign.center)),IconButton(onPressed:()=>p.selectMonth(DateTime(p.month.year,p.month.month+1)),icon:const Icon(Icons.chevron_right))]),
      const BudgetPanel(),const SizedBox(height:16),Text('Total expenses: ${money(p.expenses)}',style:Theme.of(context).textTheme.titleLarge),
      if(entries.isEmpty) const Padding(padding:EdgeInsets.all(24),child:Center(child:Text('No expenses this month.'))) else ...[
        SizedBox(height:250,child:PieChart(PieChartData(centerSpaceRadius:45,sectionsSpace:2,sections:[for(var i=0;i<entries.length;i++) PieChartSectionData(value:entries[i].value,color:colors[i%colors.length],radius:65,showTitle:false)]))),
        for(var i=0;i<entries.length;i++) ListTile(leading:Icon(Icons.circle,color:colors[i%colors.length]),title:Text(entries[i].key),subtitle:Text('${(entries[i].value/p.expenses*100).toStringAsFixed(1)}%'),trailing:Text(money(entries[i].value))),
      ],
      OutlinedButton.icon(onPressed:() async {try {await SharePlus.instance.share(ShareParams(files:[XFile.fromData(Uint8List.fromList(utf8.encode(p.exportCsv())),mimeType:'text/csv')],fileNameOverrides:['walletwave-${DateFormat('yyyy-MM').format(p.month)}.csv'],downloadFallbackEnabled:true));} catch (_) {if(context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Could not export transactions.')));}},icon:const Icon(Icons.share),label:const Text('Export monthly CSV')),
    ])));
  }
}
