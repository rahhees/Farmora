const mongoose = require('mongoose');

// Define a schema for your data
const registrationSchema = new mongoose.Schema({
    LOGIN_id: {type: mongoose.Schema.Types.ObjectId, ref: 'login_table', required: true},
    name: String,
    gender: String,
    dob: String,
    email: String,
    phone: String,
    qualification: String
  

});
// Create a model from the schema
const Registration = mongoose.model('registration_table', registrationSchema);

module.exports = Registration;