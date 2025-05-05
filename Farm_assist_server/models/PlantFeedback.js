const mongoose = require('mongoose');

// Define a schema for your data
const plantfeedbackSchema = new mongoose.Schema({
    
    FARMER_id: {type: mongoose.Schema.Types.ObjectId, ref: 'farmer_table', required: true},
    PLANT_id: {type: mongoose.Schema.Types.ObjectId, ref: 'plant_table', required: true},
  feedback: String,
  rating: String,
  date:Date,
 

});
// Create a model from the schema
const Plantfeedback = mongoose.model('plantfeedback_table', plantfeedbackSchema);

module.exports = Plantfeedback;