const mongoose = require('mongoose');

// Define a schema for your data
const publicnotificationSchema = new mongoose.Schema({
 
    OFFICER_id: {type: mongoose.Schema.Types.ObjectId, ref: 'officer_table', required: true},
    title:String,
    description:String,
    date:Date,
  

});
// Create a model from the schema
const PublicNotification = mongoose.model('publicnotification_table', publicnotificationSchema);

module.exports = PublicNotification;