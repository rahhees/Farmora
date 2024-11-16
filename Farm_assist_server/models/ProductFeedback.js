const mongoose = require('mongoose');

// Define a schema for your data
const productfeedbackSchema = new mongoose.Schema({
 
  feedback: String,
  rating: String,
  date:Date,
  USER_id: {type: mongoose.Schema.Types.ObjectId, ref: 'user_table', required: true},
  PRODUCT_id: {type: mongoose.Schema.Types.ObjectId, ref: 'product_table', required: true},
  

});
// Create a model from the schema
const Productfeedback = mongoose.model('productfeedback_table', productfeedbackSchema);

module.exports = Productfeedback;