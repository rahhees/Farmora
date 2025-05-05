const mongoose = require('mongoose');

// Define a schema for your data
const ProductorderdetailsSchema = new mongoose.Schema({
 
  PRODUCT_ORDER_id: {type: mongoose.Schema.Types.ObjectId, ref: 'product_order_table', required: true},
  PRODUCT_id: {type: mongoose.Schema.Types.ObjectId, ref: 'product_table', required: true},
  quantity:String,
  total_amount:String,
  status:String,
  date:Date

});
// Create a model from the schema
const Productorderdetails = mongoose.model('productorderdetails_table', ProductorderdetailsSchema);

module.exports = Productorderdetails;