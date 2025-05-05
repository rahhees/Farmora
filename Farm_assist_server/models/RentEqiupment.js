const mongoose = require('mongoose');

// Define a schema for your data
const rentalequipmentSchema = new mongoose.Schema({
 
 
  name: String,
  category:String,
  price: Number,
  description:String,
  quantity:Number,
  image:String,
  place:String,
  phone:Number,
  FARMER_id: {type: mongoose.Schema.Types.ObjectId, ref: 'farmer_table', required: true},

});
// Create a model from the schema
const Rentalequipment = mongoose.model('rentalequipment_table', rentalequipmentSchema);

module.exports = Rentalequipment;