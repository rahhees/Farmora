const mongoose = require('mongoose');

// Define a schema for your data
const productSchema = new mongoose.Schema({
 
  name: String,
  category:String,
  price: Number,
  description:String,
  quantity:Number,
  image:String,
  //USER_id: {type: mongoose.Schema.Types.ObjectId, ref: 'user_table', required: true},
  FARMER_id: {type: mongoose.Schema.Types.ObjectId, ref: 'farmer_table', required: true},

});
// Create a model from the schema
const Product = mongoose.model('product_table', productSchema);

module.exports = Product;