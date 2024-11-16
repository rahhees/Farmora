const mongoose = require('mongoose');

// Define a schema for your data
const orderSchema = new mongoose.Schema({
 
  total_amount: Number,
  USER_id: {type: mongoose.Schema.Types.ObjectId, ref: 'user_table', required: true},


});
// Create a model from the schema
const Order = mongoose.model('order_table', orderSchema);

module.exports = Order;