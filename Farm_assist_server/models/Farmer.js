const mongoose = require('mongoose');

// Define a schema for your data
const farmerSchema = new mongoose.Schema({
 
    LOGIN_id: {type: mongoose.Schema.Types.ObjectId, ref: 'login_table', required: true},
 
    name: String,
    phone_no: Number,
    e_mail:String,
    place:String,
    post:String,
    pin:Number,
    adhar_no:Number

});
// Create a model from the schema
const Farmer= mongoose.model('farmer_table', farmerSchema);

module.exports = Farmer;