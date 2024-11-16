const mongoose = require('mongoose');

// Define a schema for your data
const userSchema = new mongoose.Schema({
   
    LOGIN_id: {type: mongoose.Schema.Types.ObjectId, ref: 'login_table', required: true},
 
  name: String,
  phone_no: Number,
  e_mail:String,
  place:String,
  post:String,
  pin:Number,


});
// Create a model from the schema
const User = mongoose.model('user_table', userSchema);

module.exports = User;