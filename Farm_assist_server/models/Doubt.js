const mongoose = require('mongoose');

// Define a schema for your data
const doubtSchema = new mongoose.Schema({
 
    FARMER_id: {type: mongoose.Schema.Types.ObjectId, ref: 'farmer_table', required: true},
    OFFICER_id: {type: mongoose.Schema.Types.ObjectId, ref: 'officer_table', required: true},
    question:String,
    description:String,
    status:String,
    response:String
  

});
// Create a model from the schema
const Doubt = mongoose.model('doubt_table', doubtSchema);

module.exports = Doubt;