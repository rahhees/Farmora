const mongoose = require('mongoose');

// Define a schema for your data
const paymentSchema = new mongoose.Schema({
 
 amount:Number,
 status:String,
 date:Date,
 ORDER_id: {type: mongoose.Schema.Types.ObjectId, ref: 'order_table', required: true},


});
// Create a model from the schema
const Payment = mongoose.model('payment_table', paymentSchema);

module.exports = Payment;