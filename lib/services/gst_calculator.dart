/// Calculates the total price including GST.
/// 
/// The [price] is the base amount excluding tax.
/// The [gstRate] is the total percentage of GST to apply.
double calculateTotal(double price, double gstRate) {
  // 1. Calculate the total GST amount based on the rate
  double gstAmount = (price * gstRate) / 100;
  
  // 2. Split the total GST evenly into CGST and SGST components
  double cgst = gstAmount / 2;
  double sgst = gstAmount / 2;
  
  // 3. Keep the final total price by combining the base price and both taxes
  double finalTotal = price + cgst + sgst;
  
  return finalTotal;
}
