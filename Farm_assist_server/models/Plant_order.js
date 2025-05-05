const mongoose = require('mongoose');

// Define a schema for your data
const plantorderSchema = new mongoose.Schema({
 
  FARMER_id: {type: mongoose.Schema.Types.ObjectId, ref: 'farmer_table', required: true},
  amount: Number,
  status:String,
  date:Date,

  
 

});
// Create a model from the schema
const Plantorder = mongoose.model('plantorder_table', plantorderSchema);

module.exports = Plantorder;