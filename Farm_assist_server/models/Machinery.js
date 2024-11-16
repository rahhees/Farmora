const mongoose = require('mongoose');

// Define a schema for your data
const machinerySchema = new mongoose.Schema({
 
    name: String,
    category:String,
    price: Number,
    description:String,
    quantity:Number,
    img:String,
    OFFICER_id: {type: mongoose.Schema.Types.ObjectId, ref: 'officer_table', required: true},
    SUBSIDY_id: {type: mongoose.Schema.Types.ObjectId, ref: 'subsidy_table', required: true},
    PAYMENT_id: {type: mongoose.Schema.Types.ObjectId, ref: 'payment_table', required: true},

  
});
// Create a model from the schema
const Machinery = mongoose.model('machinery_table', machinerySchema);

module.exports = Machinery;