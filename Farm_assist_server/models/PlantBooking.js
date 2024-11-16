const mongoose = require('mongoose');

// Define a schema for your data
const plantbookingSchema = new mongoose.Schema({
 
 date:Date,
  PLANT_id: {type: mongoose.Schema.Types.ObjectId, ref: 'plant_table', required: true},
  FARMER_id: {type: mongoose.Schema.Types.ObjectId, ref: 'farmer_table', required: true},
  status:String,
  quantity:Number,
  notes:String

});
// Create a model from the schema
const Plantbooking = mongoose.model('plantbooking_table', plantbookingSchema);

module.exports = Plantbooking;