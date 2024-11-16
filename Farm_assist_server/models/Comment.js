const mongoose = require('mongoose');

// Define a schema for your data
const commentSchema = new mongoose.Schema({
 
    FARMER_id: {type: mongoose.Schema.Types.ObjectId, ref: 'farmer_table', required: true},
    POST_id: {type: mongoose.Schema.Types.ObjectId, ref: 'post_table', required: true},
    comment:String,
    date:Date,
    like:String
  

});
// Create a model from the schema
const Comment = mongoose.model('comment_table', commentSchema);

module.exports = Comment;