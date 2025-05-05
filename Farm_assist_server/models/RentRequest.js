const mongoose = require('mongoose');

// Define a schema for your data
const rentrequestSchema = new mongoose.Schema({
 
    FARMER_id: {type: mongoose.Schema.Types.ObjectId, ref: 'farmer_table', required: true},
    RENT_EQP_ID: {type: mongoose.Schema.Types.ObjectId, ref: 'rentalequipment_table', required: true},
   from_date:Date,
   to_date:Date,
   amount:Number,
   status:String


});
// Create a model from the schema
const Rentrequest= mongoose.model('rentrequest_table', rentrequestSchema);

module.exports = Rentrequest;