const mongoose = require('mongoose');

// Define a schema for your data
const plantorderdetailsSchema = new mongoose.Schema({
 
  ORDER_id: {type: mongoose.Schema.Types.ObjectId, ref: 'plantorder_table', required: true},
  PLANT_id: {type: mongoose.Schema.Types.ObjectId, ref: 'plants_table', required: true},
  date:Date,
  quantity:Number,
  total_amount:Number,

});
// Create a model from the schema
const Plantorderdetails = mongoose.model('plant_order_details_table', plantorderdetailsSchema);

module.exports = Plantorderdetails;