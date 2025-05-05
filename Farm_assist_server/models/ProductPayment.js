const mongoose = require('mongoose');

// Define a schema for your data
const productpaymentSchema = new mongoose.Schema({
 
 amount:Number,
 status:String,
 date:Date,
 PRODUCT_ORDER_id: {type: mongoose.Schema.Types.ObjectId, ref: 'product_order_table', required: true},


});
// Create a model from the schema
const ProductPayment = mongoose.model('product_payment_table', productpaymentSchema);

module.exports = ProductPayment;