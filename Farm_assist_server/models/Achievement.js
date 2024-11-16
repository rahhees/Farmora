const mongoose = require('mongoose');

// Define a schema for your data
const achievementSchema = new mongoose.Schema({
 
    FARMER_id: {type: mongoose.Schema.Types.ObjectId, ref: 'farmer_table', required: true},
    OFFICER_id: {type: mongoose.Schema.Types.ObjectId, ref: 'officer_table', required: true},
    achievement_title:String,
    description:String,
    achievement_date:Date,
    level:String

});
// Create a model from the schema
const Achievement = mongoose.model('achievement_table', achievementSchema);

module.exports = Achievement;