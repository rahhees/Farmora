const mongoose = require('mongoose');

// Define a schema for your data
const plantsSchema = new mongoose.Schema({
 
  name: String,
  category:String,
  description:String,
  price: Number,
  quantity:Number,
  image:String,
  OFFICER_id: {type: mongoose.Schema.Types.ObjectId, ref: 'officer_table', required: true},


});
// Create a model from the schema
const Plants = mongoose.model('plants_table', plantsSchema);

module.exports = Plants;