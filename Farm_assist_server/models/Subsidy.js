const mongoose = require('mongoose');

// Define a schema for your data
const subsidySchema = new mongoose.Schema({
    FARMER_id: { type: mongoose.Schema.Types.ObjectId, ref: 'farmer_table', required: true },
    MACHINERY_id: { type: mongoose.Schema.Types.ObjectId, ref: 'machinery_table', required: true },
    ORDER_DETAILS_id: {type: mongoose.Schema.Types.ObjectId, ref: 'machinery_orderdetails_table', required: true},
    
    
    name: String,
    gender: String,
    phone: Number,

    place: String,
    post: String,
    pin: Number,
    adharno: String,
    image: String,
    dob:String,
    lrimage:String, //landreciept image
    farmcategory: String, //farmer category
    farmtype: String, //farmer type:Sc/St
    date: Date,
    applicationstatus: String,

    
    accname: String,
    ifsccode: String, 
    bankname: String, 
    accountno:String,
    passbookimage:String,
    subsidyamount:String,

});
// Create a model from the schema
const Subsidy = mongoose.model('subsidy_table', subsidySchema);

module.exports = Subsidy;