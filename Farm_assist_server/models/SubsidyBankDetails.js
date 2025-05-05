const mongoose = require('mongoose');

// Define a schema for your data
const subsidybankdetailsSchema = new mongoose.Schema({
    FARMER_id: { type: mongoose.Schema.Types.ObjectId, ref: 'farmer_table', required: true },
    SUBSIDY_id: { type: mongoose.Schema.Types.ObjectId, ref: 'subsidy_table', required: true },
    accname: String,
    ifsccode: String, 
    bankname: String, 
    accountno:String,
    passbookimage:String,
  

});
// Create a model from the schema
const Subsidybankdetails = mongoose.model('subsidybankdetails_table', subsidybankdetailsSchema);

module.exports = Subsidybankdetails;