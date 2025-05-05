const mongoose = require('mongoose');

// Define a schema for your data
const schemeSchema = new mongoose.Schema({
 
  name:String, //subsidyname
 title:String,
 description:String,
 eligibilty:String,
 link:String,
 image:String,
 OFFICER_id: {type: mongoose.Schema.Types.ObjectId, ref: 'officer_table', required: true},
 
});
// Create a model from the schema
const Scheme = mongoose.model('scheme_table', schemeSchema);

module.exports = Scheme;