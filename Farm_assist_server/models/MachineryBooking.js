const mongoose = require('mongoose');

// Define a schema for your data
const machinerybookingSchema = new mongoose.Schema({
 
 date:Date,
  MACHINERY_id: {type: mongoose.Schema.Types.ObjectId, ref: 'plant_table', required: true},
  FARMER_id: {type: mongoose.Schema.Types.ObjectId, ref: 'farmer_table', required: true},
  status:String,
  quantity:Number,
  notes:String

});
// Create a model from the schema
const Machinerybooking = mongoose.model('machinerybooking_table', machinerybookingSchema);

module.exports = Machinerybooking;