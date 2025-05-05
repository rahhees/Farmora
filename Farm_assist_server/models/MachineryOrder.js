const mongoose = require('mongoose');

// Define a schema for your data
const machineryorderSchema = new mongoose.Schema({
 
  FARMER_id: {type: mongoose.Schema.Types.ObjectId, ref: 'farmer_table', required: true},
  amount: Number,
  status:String,
  date:Date,
  payment_status:String,
  shipping_address:String,
 

});
// Create a model from the schema
const Machineryorder = mongoose.model('machineryorder_table', machineryorderSchema);

module.exports = Machineryorder;