const mongoose = require('mongoose');

// Define a schema for your data
const subsidySchema = new mongoose.Schema({
 
  
  SCHEME_id: {type: mongoose.Schema.Types.ObjectId, ref: 'scheme_table', required: true},
 MACHINERY_id: {type: mongoose.Schema.Types.ObjectId, ref: 'machinery_table', required: true},
amount:Number,
date:Date,
state:String,
gender:String,
farmer_category:String
});
// Create a model from the schema
const Subsidy = mongoose.model('subsidy_table', subsidySchema);

module.exports = Subsidy;