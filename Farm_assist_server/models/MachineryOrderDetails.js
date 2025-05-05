const mongoose = require('mongoose');

// Define a schema for your data
const machineryorderdetailsSchema = new mongoose.Schema({
 
  ORDER_id: {type: mongoose.Schema.Types.ObjectId, ref: 'machineryorder_table', required: true},
  MACHINERY_id: {type: mongoose.Schema.Types.ObjectId, ref: 'machinery_table', required: true},
  date:Date,
  quantity:Number,
  total_amount:Number,

});
// Create a model from the schema
const machineryorderdetails = mongoose.model('machinery_orderdetails_table', machineryorderdetailsSchema);

module.exports = machineryorderdetails;