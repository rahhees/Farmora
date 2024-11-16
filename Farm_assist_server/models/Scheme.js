const mongoose = require('mongoose');

// Define a schema for your data
const schemeSchema = new mongoose.Schema({
 
  name:String,
  description:String
});
// Create a model from the schema
const Scheme = mongoose.model('scheme_table', schemeSchema);

module.exports = Scheme;