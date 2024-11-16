const mongoose = require('mongoose');

// Define a schema for your data
const notificationSchema = new mongoose.Schema({
 
    FARMER_id: {type: mongoose.Schema.Types.ObjectId, ref: 'farmer_table', required: true},
    OFFICER_id: {type: mongoose.Schema.Types.ObjectId, ref: 'officer_table', required: true},
   notification:String,
    details:String,
   date:Date,
  

});
// Create a model from the schema
const Notification = mongoose.model('notification_table', notificationSchema);

module.exports = Notification;