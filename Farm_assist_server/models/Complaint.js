const mongoose = require('mongoose');

// Define a schema for your data
const complaintSchema = new mongoose.Schema({
 

  title:String,
  description: String,
  date:Date,
  reply:String,
 FARMER_id: {type: mongoose.Schema.Types.ObjectId, ref: 'farmer_table', required: true},
  

 
});
// Create a model from the schema
const Complaint= mongoose.model('complaint_table', complaintSchema);

module.exports = Complaint;

//need to confirm before proccessing