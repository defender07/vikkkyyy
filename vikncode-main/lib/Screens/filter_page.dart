import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class FilterPage extends StatefulWidget {
  @override
  _FilterPageState createState() => _FilterPageState();
}

class _FilterPageState extends State<FilterPage> {
  DateTime? startDate;
  DateTime? endDate;
  String selectedStatus = 'Pending';
  String? selectedCustomer;
  List<String> customers = ['savad farooque', 'john doe', 'jane smith'];
  final DateFormat formatter = DateFormat('dd/MM/yyyy');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text('Filters'),
        leading: Icon(Icons.arrow_back),
        actions: [
          Icon(Icons.remove_red_eye_outlined, color: Colors.white),
          SizedBox(width: 10),
          TextButton(
            onPressed: () {},
            child: Text("Filter", style: TextStyle(color: Colors.blue)),
          ),
          SizedBox(width: 10),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.only(left: 12,right: 21,top: 21),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 100,right: 100,top: 10),
              child: DropdownButtonFormField<String>(
                dropdownColor: Colors.grey[900],
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.grey[850],
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
                value: "This Month",
                items: ["This Month", "Last Month", "Custom"]
                    .map((e) => DropdownMenuItem(child: Text(e), value: e))
                    .toList(),
                onChanged: (_) {},
              ),
            ),
            SizedBox(height: 16),
            Row(
              children: [
                _buildDatePicker("Start Date", true),
                SizedBox(width: 12),
                _buildDatePicker("End Date", false),
              ],
            ),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStatusChip("Pending"),
                _buildStatusChip("Invoiced"),
                _buildStatusChip("Cancelled"),
              ],
            ),
            SizedBox(height: 16),
            DropdownButtonFormField<String>(
              dropdownColor: Colors.grey[900],
              value: selectedCustomer,
              onChanged: (value) {
                setState(() {
                  selectedCustomer = value;
                });
              },
              items: customers.map((customer) {
                return DropdownMenuItem(
                  value: customer,
                  child: Text(customer, style: TextStyle(color: Colors.white)),
                );
              }).toList(),
              decoration: InputDecoration(
                hintText: "Customer",
                hintStyle: TextStyle(color: Colors.white54),
                filled: true,
                fillColor: Colors.grey[850],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            SizedBox(height: 16),
            if (selectedCustomer != null)
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[850],
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(selectedCustomer!, style: TextStyle(color: Colors.white)),
                    SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedCustomer = null;
                        });
                      },
                      child: Icon(Icons.close, color: Colors.blue, size: 18),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    final isSelected = selectedStatus == status;
    return ChoiceChip(
      label: Text(status, style: TextStyle(color: isSelected ? Colors.white : Colors.white70)),
      selected: isSelected,
      selectedColor: Colors.blue,
      backgroundColor: Colors.grey[850],
      onSelected: (_) {
        setState(() {
          selectedStatus = status;
        });
      },
    );
  }

  Widget _buildDatePicker(String label, bool isStart) {
    DateTime? date = isStart ? startDate : endDate;
    return Expanded(
      child: GestureDetector(
        onTap: () async {
          DateTime? picked = await showDatePicker(
            context: context,
            initialDate: DateTime.now(),
            firstDate: DateTime(2020),
            lastDate: DateTime(2030),
            builder: (context, child) {
              return Theme(
                data: ThemeData.dark(),
                child: child!,
              );
            },
          );
          if (picked != null) {
            setState(() {
              if (isStart) {
                startDate = picked;
              } else {
                endDate = picked;
              }
            });
          }
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.grey[850],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(Icons.calendar_today, color: Colors.blue, size: 18),
              SizedBox(width: 8),
              Text(
                date != null ? formatter.format(date) : label,
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
