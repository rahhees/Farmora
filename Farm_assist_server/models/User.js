const mongoose = require('mongoose');

// Define a schema for your data
const userSchema = new mongoose.Schema({
   
    LOGIN_id: {type: mongoose.Schema.Types.ObjectId, ref: 'login_table', required: true},
 
    name: String,
    gender:String,
    phone: Number,
    post: String,
    place:String,
    pin:Number,
    image:String


});
// Create a model from the schema
const User = mongoose.model('user_table', userSchema);

module.exports = User;