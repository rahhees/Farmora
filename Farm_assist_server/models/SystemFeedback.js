const mongoose = require('mongoose');

// Define a schema for your data
const systemfeedbackSchema = new mongoose.Schema({
 
    feedback: String,
    rating: String,
    date:Date,
    LOGIN_id: {type: mongoose.Schema.Types.ObjectId, ref: 'login_table', required: true},
    

});
// Create a model from the schema
const Systemfeedback = mongoose.model('systemfeedback_table', systemfeedbackSchema);

module.exports = Systemfeedback;