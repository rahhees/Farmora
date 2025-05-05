const mongoose = require('mongoose');

// Define a schema for your data
const productorderSchema = new mongoose.Schema({
  
  USER_id: {type: mongoose.Schema.Types.ObjectId, ref: 'user_table', required: true},
  amount: Number,
  status:String,
  date:Date,
  payment_status:String,
  shipping_address:String,

});
// Create a model from the schema
const Productorder = mongoose.model('product_order_table', productorderSchema);

module.exports = Productorder;