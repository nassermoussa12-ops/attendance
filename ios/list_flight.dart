
import 'package:flutter/material.dart';
import 'flight.dart';
import 'details.dart';

class ShowFlights extends StatefulWidget {
  const ShowFlights({super.key});


  State<ShowFlights> createState() => ShowFlightsState();
}

class ShowFlightsState extends State<ShowFlights> {
  String _title = 'List of Flights';
  int _totalConsumption = 0;


  void initState() {
    super.initState();
    _totalConsumption = 0;
    for (var f in flights) {
      _totalConsumption += f.fuelConsumption;
    }
  }


  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text(_title),
          centerTitle: true,
        ),
        body: Column(
            children: [
              const SizedBox(height: 10),
              Text(
                'Tota Consumption:$_totalConsumption',
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.builder(
                  itemCount: flights.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      leading: IconButton(
                        icon: const Icon(Icons.image),
                        onPressed: () {
                          setState(() {
                            _title =
                            'Date: ${flights[index].date} Fuel Consumption:${flights[index].fuelConsumption}';
                          });
                        },
                      ),
                      title: Text(flights[index].toString()),
                      trailing: IconButton(
                        icon: const Icon(Icons.open_in_new),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  ShowDetails(flight: flights[index]),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
             ),
            );
      }
}