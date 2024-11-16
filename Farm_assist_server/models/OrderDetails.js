const mongoose = require('mongoose');

// Define a schema for your data
const orderdetailsSchema = new mongoose.Schema({
 
  ORDER_id: {type: mongoose.Schema.Types.ObjectId, ref: 'order_table', required: true},
  PRODUCT_id: {type: mongoose.Schema.Types.ObjectId, ref: 'product_table', required: true},
  quantity:Number,
  amount:Number

});
// Create a model from the schema
const Orderdetails = mongoose.model('orderdetails_table', orderdetailsSchema);

module.exports = Orderdetails;