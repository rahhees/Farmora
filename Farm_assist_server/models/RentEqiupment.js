const mongoose = require('mongoose');

// Define a schema for your data
const rentalequipmentSchema = new mongoose.Schema({
 
  username: String,
  password: String,
  type: String,

});
// Create a model from the schema
const Rentalequipment = mongoose.model('rentalequipment_table', rentalequipmentSchema);

module.exports = Rentalequipment;