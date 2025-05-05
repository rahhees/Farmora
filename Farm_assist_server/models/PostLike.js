const mongoose = require('mongoose');

// Define a schema for your data
const postlikeSchema = new mongoose.Schema({
 
    FARMER_id: {type: mongoose.Schema.Types.ObjectId, ref: 'farmer_table', required: true},
    POST_id: {type: mongoose.Schema.Types.ObjectId, ref: 'post_table', required: true},
    like:String,
    
  

});
// Create a model from the schema
const Postlike = mongoose.model('postlike_table', postlikeSchema);

module.exports = Postlike;