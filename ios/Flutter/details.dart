import 'package:flutter/material.dart';
import 'flight.dart';

class ShowDetails extends StatelessWidget {
  final Flight flight;

  const ShowDetails({super.key, required this.flight});


  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text(flight.toString()),
          centerTitle: true,
        ),
        body: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Image.network(
                    flight.fromImage,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 10),
                const Icon(Icons.arrow_forward),
                const SizedBox(width: 10),
                Expanded(
                  child: Image.network(
                    flight.toImage,
                    fit: BoxFit.cover,
                  ),
                ),
              ],
            ),
             ),
            );
      }
}