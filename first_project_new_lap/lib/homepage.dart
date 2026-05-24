import 'package:first_project_new_lap/counter_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'decrementModel.dart';

class Homepage extends StatelessWidget {
  const Homepage({super.key});

  @override
  Widget build(BuildContext context) {
    var counter = Provider.of<CounterModel>(context);
    var number = Provider.of<Decrementmodel>(context);
    return Consumer2< CounterModel, Decrementmodel >(
      builder: (context, counter, number, child) => Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.black,
          title: Text(
            "FAAAAAA",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          leading: Icon(Icons.menu, color: Colors.white),
          elevation: 6,
        ),
        body: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(counter.count.toString()),
        ),
        floatingActionButton: GestureDetector(
          onDoubleTap: (){
            final counter = context.read<Decrementmodel>();
            counter.decrement();
          },
          child: FloatingActionButton(
            onPressed: () {
             // get class
              final counter = context.read<CounterModel>();
              // increment method usage
              counter.increment();
            },
            child: Icon(Icons.add),
          ),
        ),
      ),
    );
  }
}
