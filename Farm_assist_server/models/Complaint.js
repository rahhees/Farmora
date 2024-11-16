const mongoose = require('mongoose');

// Define a schema for your data
const complaintSchema = new mongoose.Schema({
 
  complaint: String,
  reply: String,
  date:Date,
  USER_id: {type: mongoose.Schema.Types.ObjectId, ref: 'user', required: true},


});
// Create a model from the schema
const Complaint= mongoose.model('complaint_table', complaintSchema);

module.exports = Complaint;