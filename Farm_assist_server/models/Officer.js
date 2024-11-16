const mongoose = require('mongoose');

// Define a schema for your data
const officerSchema = new mongoose.Schema({
 
    LOGIN_id: {type: mongoose.Schema.Types.ObjectId, ref: 'login_table', required: true},
    name: String,
    position: String,
    phone: Number,
    gender:String,
    email:String,
    place:String,
    post:String,
    pin:Number,
    image:String,
});
// Create a model from the schema
const Officer = mongoose.model('officer_table', officerSchema);

module.exports = Officer;