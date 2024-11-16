const mongoose = require('mongoose');

// Define a schema for your data
const postschema = new mongoose.Schema({
 
    FARMER_id: {type: mongoose.Schema.Types.ObjectId, ref: 'farmer_table', required: true},
    image:String,
   
    description:String,
    date:Date,
    time:TimeRanges
  

});
// Create a model from the schema
const Post = mongoose.model('Post_table', postschema);

module.exports = Post;