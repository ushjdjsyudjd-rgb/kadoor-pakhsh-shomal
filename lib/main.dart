import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() => runApp(MaterialApp(
  home: KadoorStore(), 
  debugShowCheckedModeBanner: false,
  theme: ThemeData(fontFamily: 'Tahoma'), // یا هر فونت فارسی که دارید
));

class KadoorStore extends StatefulWidget {
  @override
  _KadoorStoreState createState() => _KadoorStoreState();
}

class _KadoorStoreState extends State<KadoorStore> {
  List products = [];
  bool isLoading = true;
  
  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  fetchProducts() async {
    final response = await http.get(Uri.parse('https://sheetdb.io/api/v1/czatwlt4x2234'));
    if (response.statusCode == 200) {
      setState(() {
        products = json.decode(response.body);
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F5F5),
      appBar: AppBar(title: Text("کادور پخش شمال"), backgroundColor: Color(0xFFC62828), centerTitle: true),
      body: isLoading 
        ? Center(child: CircularProgressIndicator(color: Color(0xFFC62828)))
        : GridView.builder(
            padding: EdgeInsets.all(12),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, childAspectRatio: 0.75, mainAxisSpacing: 12, crossAxisSpacing: 12
            ),
            itemCount: products.length,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => DetailPage(product: products[index]))),
                child: Container(
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                  child: Column(
                    children: [
                      Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.network(products[index]['image'], fit: BoxFit.cover))),
                      Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text(products[index]['title'], style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.right),
                      ),
                      Text("${products[index]['price']} تومان", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                      SizedBox(height: 8),
                    ],
                  ),
                ),
              );
            },
          ),
    );
  }
}

class DetailPage extends StatelessWidget {
  final dynamic product;
  DetailPage({this.product});

  final TextEditingController _phoneController = TextEditingController();

  // تابع ارسال سفارش به اکسل
  submitOrder(BuildContext context) async {
    if (_phoneController.text.length < 11) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("شماره موبایل معتبر نیست")));
      return;
    }

    String orderId = (DateTime.now().millisecondsSinceEpoch % 100000).toString();
    
    // لینک API شیت Orders را اینجا بگذارید
    final response = await http.post(
      Uri.parse('لینک_API_شیت_سفارشات_شما'), 
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "data": [
          {
            "order_id": orderId,
            "product_name": product['title'],
            "customer_phone": _phoneController.text,
            "status": "در انتظار تماس"
          }
        ]
      }),
    );

    if (response.statusCode == 201) {
      showDialog(
        context: context, 
        builder: (c) => AlertDialog(
          title: Text("سفارش ثبت شد", textAlign: TextAlign.center),
          content: Text("کد رهگیری شما: $orderId \n\n کارشناسان کادور به زودی با شما تماس می‌گیرند.", textAlign: TextAlign.center),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text("تایید"))],
        )
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, iconTheme: IconThemeData(color: Colors.black)),
      extendBodyBehindAppBar: true,
      body: Column(
        children: [
          Expanded(child: Image.network(product['image'], fit: BoxFit.cover, width: double.infinity)),
          Container(
            padding: EdgeInsets.all(25),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(40))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(product['title'], style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                Text("${product['price']} تومان", style: TextStyle(fontSize: 20, color: Colors.red)),
                SizedBox(height: 20),
                TextField(
                  controller: _phoneController,
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(
                    hintText: "شماره موبایل (جهت هماهنگی ارسال)",
                    filled: true, fillColor: Colors.grey[100],
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none)
                  ),
                  keyboardType: TextInputType.phone,
                ),
                SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF2196F3), minimumSize: Size(double.infinity, 60),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))
                  ),
                  onPressed: () => submitOrder(context),
                  child: Text("ثبت سفارش و تماس با من", style: TextStyle(color: Colors.white, fontSize: 18)),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
