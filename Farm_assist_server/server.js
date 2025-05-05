const express = require('express')
const { MongoClient } = require('mongodb');
const db = require('./config/db')
const multer = require('multer'); //for image upload
const path = require('path')
const fs = require('fs');
const mongoose = require("mongoose");
const ObjectId = mongoose.Types.ObjectId;
app = express()
app.use(express.json());

const nodemailer = require('nodemailer')
const cors = require('cors');


// If you are expecting URL-encoded data (e.g., from HTML forms), add:
app.use(express.urlencoded({ extended: true }));

const storage = multer.diskStorage({
    destination: function (req, file, cb) {
        cb(null, 'uploads/'); // Ensure 'uploads/' directory exists
    },
    filename: function (req, file, cb) {
        // Generate a unique filename with timestamp
        cb(null, Date.now() + '-' + file.originalname);
    }
});

// Multer upload instance
const upload = multer({ storage: storage });

// Serve static files correctly
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));
//______________TABLES___________________


const login_table = require('./models/Login')
const officer_table = require('./models/Officer')
const machinery_table = require('./models/Machinery')
const plant_table = require('./models/Plants')
const farmer_table = require('./models/Farmer')
const user_table = require('./models/User')
const notification_table = require('./models/Notification');
const publicnotification_table = require('./models/PublicNotification')
const Farmer = require('./models/Farmer');
const { title } = require('process');
const complaint_table = require('./models/Complaint');
const scheme_table = require('./models/Scheme');
const doubt_table = require('./models/Doubt')
const feedback_table = require('./models/PlantFeedback');
const subsidy_table = require('./models/Subsidy')
const machinery_order_table = require('./models/MachineryOrder')
const machinery_order_details_table = require('./models/MachineryOrderDetails')
const product_table = require('./models/Product')
const systemfeedback_table = require('./models/SystemFeedback');
const { type } = require('os');
const payment_table = require('./models/Payment')
const plant_order_details_table = require("./models/Plant_order_details")
const plant_order_table = require("./models/Plant_order")
const rentalequipment_table = require("./models/RentEqiupment")
const post_table = require("./models/Post")
const comment_table = require("./models/Comment")
const postlike_table = require("./models/PostLike");
const rentrequest_table = require('./models/RentRequest');
const PublicNotification = require('./models/PublicNotification');
const Productorder = require("./models/ProductOrder")
const Productorderdetails = require("./models/ProductOrderDetails");
const ProductPayment = require('./models/ProductPayment');







const transporter = nodemailer.createTransport({
    service: 'gmail',
    auth: {
    user: 'arshaqtk5@gmail.com',
    pass: 'napm amno icdd vbdm'
}
  });

app.post('/sendemail', async (req, res) => {
    const {email}=req.body;
   
    const e = await login_table.find({ username: email });
    if(e.length>0)
      {
      const mailOptions = {
      from: 'saniyakrishnaa@gmail.com',
      to: email ,
      subject: 'Forgot Password',
      text: 'Your password is '+e[0].password
    };
  
    // Send email
    transporter.sendMail(mailOptions, (error, info) => {
      if (error) {
        console.error('Error sending email:', error);
        res.json({'status':'Not ok'})
      } else {
        console.log('Email sent:', info.response);
        res.json({'status':'ok'})
      }
    });
  }
  else
  {
    res.send('Invalid email');
  }
  });


  app.post('/app_reset_password', async (req, res) => {
    const {email}=req.body;
    console.log("app_reset_password")
   
    const e = await login_table.find({ username: email });
    if(e.length>0)
      {
      const mailOptions = {
      from: 'saniyakrishnaa@gmail.com',
      to: email ,
      subject: 'Forgot Password',
      text: 'Your password is '+e[0].password
    };
  
    // Send email
    transporter.sendMail(mailOptions, (error, info) => {
      if (error) {
        console.error('Error sending email:', error);
        res.json({'status':'Not ok'})
      } else {
        console.log('Email sent:', info.response);
        res.json({'status':'ok'})
      }
    });
  }
  else
  {
    res.send('Invalid email');
  }
  });


//______________officer___registration starts here

app.post('/officerregistration', upload.single('image'), async (req, res) => {
    try {
        console.log("officerregistration", req.body);

        if (!req.file) {
            return res.status(400).json({ status: false, message: "Image is required" });
        }

        var fn = `/uploads/${req.file.filename}`;
        const { name, position, phone, gender, place, pin, post, username, password } = req.body;

        const existingUser = await login_table.findOne({ username: username });

        if (existingUser) {
            return res.json({ status: true, message: "exist" });
        }

        const log = new login_table({
            username: username,
            password: password,
            type: "pending"
        });
        await log.save();

        const reg = new officer_table({
            name: name,
            position: position,
            phone: phone,
            gender: gender,
            place: place,
            pin: pin,
            post: post,
            image: fn,
            LOGIN_id: log._id
        });
        await reg.save();

        res.json({ status: true, message: "Success" });
    } catch (e) {
        console.error("Error in officerregistration:", e);
        res.status(500).json({ status: false, message: "Internal Server Error", error: e.message });
    }
});


//__________________LOGIN_______________

app.post("/login", async (req, res) => {
    try {
        console.log("login", req.body)
        const { username, password } = req.body
        const ob = await login_table.find({ username: username, password: password })
        console.log(ob)
        if (ob.length > 0) {
            if (ob[0].type == "admin") {
                res.json({ status: true, message: "Success", type: "admin" })
            }
            else if (ob[0].type == "officer") {

                const off = await officer_table.find({ LOGIN_id: ob[0]._id })
                console.log(off)
                if (off.length > 0) {
                    res.json({ status: true, message: "Success", lid: ob[0]._id, oid: off[0]._id, type: "officer", place: off[0].place } //officer_id,login_id
                    )
                }
                else {
                    res.json({ status: false, message: "no" })
                }
            } else {
                res.json({ status: false, message: "no" })
            }


        } else {
            console.log("xxx=====")
            res.json({ status: false, message: "no" })

        }

    }
    catch (e) {
        console.log("---")
        console.log(e)
    }
})

//_________________Admin__accept__reject__officer

app.post('/Admin_Accept_officer', async (req, res) => {

    const { off_lid } = req.body;
    const reg = await login_table.findByIdAndUpdate({ _id: off_lid }, { $set: { type: "officer" } })
    reg.save()
    res.json({ status: "success", message: "Success" })

})
app.post('/Admin_Reject_officer', async (req, res) => {

    const { off_lid } = req.body;
    const reg = await login_table.findByIdAndUpdate({ _id: off_lid }, { $set: { type: "Rejected" } })
    reg.save()
    res.json({ status: "success", message: "Rejected" })

})

//_________________View_Officer__________________________________

app.post('/view_officer', async (req, res) => {
    try {
        console.log("view_officer", req.body)



        const reg = await officer_table.find({}).populate("LOGIN_id") //starts with

        console.log("--------------", reg)

        res.json({ status: true, message: "Success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})

//________________VIEW_FARMERS__________________

app.post('/view_farmers', async (req, res) => {
    try {
        console.log("view_farmers", req.body)



        const reg = await farmer_table.find({}).populate("LOGIN_id")

        console.log("--------------", reg)

        res.json({ status: true, message: "Success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})

//________________VIEW_USERS_____________________
app.post('/view_users', async (req, res) => {
    try {
        console.log("____USER__DATA____", req.body)



        const reg = await user_table.find({}).populate("LOGIN_id")

        console.log("--------------", reg)

        res.json({ status: true, message: "Success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})

//________________VIEW_SYSTEM_FEEDBACK__________________

app.post('/view_system_feedback', async (req, res) => {
    try {
        console.log("view_system_feedback", req.body)



        const reg = await systemfeedback_table.find({}).populate("LOGIN_id")

        console.log("--------------", reg)

        res.json({ status: true, message: "Success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})

//_____________VIEW_COMPLAINT_______________________

app.post('/view_complaint', async (req, res) => {
    try {
        console.log("view_complaint", req.body)


        const reg = await complaint_table.find({}).populate("FARMER_id")

        console.log("--------------", reg)

        res.json({ status: true, message: "Success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})


//____________ADD_REPLY____________________________________
app.post('/add_complaint_reply', async (req, res) => {
    try {
        console.log("add_complaint_reply", req.body)

        const { reply, id } = req.body



        const reg = await complaint_table.findByIdAndUpdate({ _id: id }, { $set: { reply: reply } })
        reg.save()


        res.json({ status: true, message: "Success" })
    }
    catch (e) {
        console.log("======", e)

    }
})

//PROFILE
app.post('/officer_view_profile', async (req, res) => {

    try {
        const { lid } = req.body
        console.log("officer_view_profile", req.body)
        const reg = await officer_table.find({ LOGIN_id: lid }).populate("LOGIN_id")

        console.log("--------------", reg)

        res.json({ status: true, message: "Success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})

app.post('/officer_view_one_profile_info', async (req, res) => {

    const { id } = req.body;
    console.log("officer_view_one_profile_info",req.body)
    const ru = await officer_table.findOne({ _id: id }).populate("LOGIN_id");
    console.log(ru)
    res.json({ status: "success", message: "success", data: ru })
})


app.post('/officer_update_profile', upload.single('image'), async (req, res) => {
    try {
        console.log("officer_update_profile", req.body)

        const { name, position, phone, gender, place, pin, post, id } = req.body
        console.log(id)

        if (!req.file) {
            const reg = await officer_table.findByIdAndUpdate({ _id: id }, { $set: { 
                 name: name,
                position: position,
                phone: phone,
                gender: gender,
                place: place,
                pin: pin,
                post: post,
               } })
            reg.save()
            res.json({ status: true, message: "Success" })
        }
        else {
            var fn = `/uploads/${req.file.filename}`
            const reg = await officer_table.findByIdAndUpdate({ _id: id }, { $set: {  
                name: name,
                position: position,
                phone: phone,
                gender: gender,
                place: place,
                pin: pin,
                post: post,
                image: fn} })
            reg.save()
            res.json({ status: true, message: "Success" })
        }



        res.json({ status: "ok", message: "Success" })
    }
    catch (e) {
        console.log("======", e)

    }
})

//--------------------------------------------MACHINERY STARTS HERE--------------------------------------------------------------------------

//______________MACHINERY_ADDING____________________


app.post('/add_machinery', upload.single('image'), async (req, res) => {
    try {
        console.log("machinery", req.body)
        var fn = `/uploads/${req.file.filename}`

        const { name, category, price, description, quantity, ofid } = req.body


        const mt = machinery_table({
            name: name,
            category: category,
            price: price,
            description: description,
            quantity: quantity,
            image: fn,
            OFFICER_id: ofid

        }).save()


        res.json({ status: true, message: "Success" })
    }
    catch (e) {
        console.log("======", e)

    }
})

//____________VIEW_MACHINERY________________________

app.post('/view_machinery', async (req, res) => {

    try {
        console.log("view_machinery", req.body)
        const { ofid } = req.body


        const reg = await machinery_table.find({ OFFICER_id: ofid })

        console.log("--------------", reg)

        res.json({ status: true, message: "Success", data: reg })

    }
    catch (e) {
        console.log("======", e)

    }
})


//______________DELETE_MACHINERY________________
app.post('/Officer_delete_machinery', async (req, res) => {

    const { machinery_id } = req.body;
    await machinery_table.findOneAndDelete({ _id: machinery_id });


    res.json({ status: true, message: "Rejected" })

})


//______________MACHINERY_UPDATE___________________
app.post('/view_one_machinery_info', async (req, res) => {

    const { machineryid } = req.body;
    console.log("view_one_machinery_info")
    const mu = await machinery_table.findOne({ _id: machineryid });
    res.json({ status: true, message: "success", data: mu })



})


app.post('/update_machinery', upload.single('image'), async (req, res) => {
    try {
        console.log("update_machinery", req.body)

        const { name, category, price, description, quantity, id } = req.body

        if (!req.file) {
            const reg = await machinery_table.findByIdAndUpdate({ _id: id }, { $set: { name: name, category: category, price: price, description: description, quantity: quantity } })
            reg.save()
            res.json({ status: true, message: "Success" })
        }
        else {
            var fn = `/uploads/${req.file.filename}`
            const reg = await machinery_table.findByIdAndUpdate({ _id: id }, { $set: { name: name, category: category, price: price, description: description, quantity: quantity, image: fn } })
            reg.save()
            res.json({ status: true, message: "Success" })
        }



        res.json({ status: true, message: "Success" })
    }
    catch (e) {
        console.log("======", e)

    }
})


//__________VIEW_MACHINERY_ORDER
app.post('/view_machinery_order', async (req, res) => {
    try {
        console.log("view_machinery_order", req.body);
        const { ofid } = req.body;

        const reg = await machinery_order_details_table
            .find({})
            .populate("MACHINERY_id")
            .populate({
                path: "ORDER_id",
                match: { status: "Paid" }, // ✅ Filter by status
                populate: { path: "FARMER_id" },
            });

        // ✅ Ensure ORDER_id is not null before filtering
        const filteredData = reg.filter(order =>
            order.ORDER_id && order.MACHINERY_id?.OFFICER_id?.toString() === ofid
        );

        console.log(filteredData);
        res.json({ status: true, message: "Success", data: filteredData });
    } catch (e) {
        console.log("======", e);
        res.status(500).json({ status: false, message: "Server Error" });
    }
});

//______________VIEW_MACHINERY_ORDER_DETAILS

app.post('/view_machinery_order_details', async (req, res) => {

    try {
        console.log("view_machinery_order_details", req.body)
        const { oid } = req.body


        const reg = await machinery_order_details_table.find({ ORDER_id: oid}).populate("MACHINERY_id")

        console.log("--------------", reg)

        res.json({ status: true, message: "Success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})

//------------------------------------------------------------------ machinery ends here--------------------------------------------



//------------------------------------------------------------------ plant starts here ---------------------------------------------

//_______________PLANT_ADDING__________________

app.post('/add_plants', upload.single('image'), async (req, res) => {
    try {
        console.log("add_plants", req.body)
        var fn = `/uploads/${req.file.filename}`

        const { name, category, price, description, quantity, ofid } = req.body


        const pt = plant_table({
            name: name,
            category: category,
            price: price,
            description: description,
            quantity: quantity,
            image: fn,
            OFFICER_id: ofid

        }).save()


        res.json({ status: true, message: "Success" })
    }
    catch (e) {
        console.log("======", e)

    }
})




//_______________VIEW_PLANTS_________________________

app.post('/view_plants', async (req, res) => {
    try {
        console.log("View_plants", req.body)
        const { ofid } = req.body


        const reg = await plant_table.find({ OFFICER_id: ofid }) //.populate("SUBSIDY_id").populate("OFFICER_id").populate("PAYMENT_id")//starts with

        console.log("--------------", reg)

        res.json({ status: true, message: "Success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})

//_________DELETE_PLANT_____________________
app.post('/Officer_delete_plant', async (req, res) => {

    const { plant_id } = req.body;
    await plant_table.findOneAndDelete({ _id: plant_id });


    res.json({ status: true, message: "Rejected" })

})



//_________UPDATE___PLANTS______________________

app.post('/view_one_plants_info', async (req, res) => {

    const { plantid } = req.body;
    console.log("view_one_plants_info")
    const da = await plant_table.findOne({ _id: plantid });
    res.json({ status: true, message: "success", data: da })



})


app.post('/update_plants', upload.single('image'), async (req, res) => {
    try {
        console.log("update_plants", req.body)

        const { name, category, price, description, quantity, id } = req.body

        if (!req.file) {
            const reg = await plant_table.findByIdAndUpdate({ _id: id }, { $set: { name: name, category: category, price: price, description: description, quantity: quantity } })
            reg.save()
            res.json({ status: true, message: "Success" })
        }
        else {
            var fn = `/uploads/${req.file.filename}`
            const reg = await plant_table.findByIdAndUpdate({ _id: id }, { $set: { name: name, category: category, price: price, description: description, quantity: quantity, image: fn } })
            reg.save()
            res.json({ status: true, message: "Success" })
        }



        res.json({ status: true, message: "Success" })
    }
    catch (e) {
        console.log("======", e)

    }
})


//__________VIEW_PLANT_ORDER
app.post('/view_plant_order', async (req, res) => {
    try {
        console.log("view_plant_order", req.body);
        const { ofid } = req.body;

        const reg = await plant_order_details_table.find({})
            .populate("PLANT_id")
            .populate({
                path: "ORDER_id",
                match: { status: "Booked" }, // ✅ Filter by status
                populate: { path: "FARMER_id" },
            });

        // ✅ Ensure ORDER_id is not null before filtering
        const filteredData = reg.filter(order => 
            order.ORDER_id && order.PLANT_id?.OFFICER_id?.toString() === ofid
        );

        console.log(filteredData);
        res.json({ status: true, message: "Success", data: filteredData });
    } catch (e) {
        console.log("======", e);
        res.status(500).json({ status: false, message: "Server Error" });
    }
});


//______________VIEW_PLANT_ORDER_DETAILS

app.post('/view_plant_order_details', async (req, res) => {

    try {
        console.log("view_plant_order_details", req.body)
        const { oid } = req.body


        const reg = await plant_order_details_table.find({ ORDER_id: oid }).populate("PLANT_id")

        console.log("--------------", reg)

        res.json({ status: true, message: "Success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})
//_________Officer_view_farmer_______________________

app.post('/officer_view_farmers', async (req, res) => {
    try {
        console.log("officer_view_farmers", req.body)
        const { place } = req.body



        const reg = await farmer_table.find({ place: place }).populate("LOGIN_id")

        console.log("--------------", reg)

        res.json({ status: true, message: "Success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})





//____________VIEW_DOUBT_____________________________
app.post('/view_doubts', async (req, res) => {

    try {
        console.log("view doubt", req.body)
        const { ofid } = req.body

        const reg = await doubt_table.find({ OFFICER_id: ofid }).populate("FARMER_id")

        console.log("--------------", reg)

        res.json({ status: true, message: "Success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})
//________notification____________________
app.post('/Officer_view_public_notification', async (req, res) => {

    try {
        console.log("Officer_view_public_notification", req.body)
        const { ofid } = req.body

        const reg = await publicnotification_table.find({ OFFICER_id: ofid })

        console.log("--------------", reg)

        res.json({ status: true, message: "Success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})

//____________ADD_SCHEME_________________________________

app.post('/add_scheme', upload.single('image'), async (req, res) => {
    try {
        console.log("add_scheme", req.body)

        var fn = `/uploads/${req.file.filename}`
        const { name, title, eligibilty, description, ofid, link } = req.body



        const st = scheme_table({
            name: name,
            title: title,
            eligibilty: eligibilty,
            description: description,
            image: fn,
            OFFICER_id: ofid,
            link: link


        }).save()


        res.json({ status: true, message: "Success" })
    }
    catch (e) {
        console.log("======", e)

    }
})


//____________________VIEW_SCHEME__________________
app.post('/view_scheme', async (req, res) => {

    try {
        console.log("View Scheme", req.body)
        const { ofid } = req.body

        const reg = await scheme_table.find({ OFFICER_id: ofid })

        console.log("--------------", reg)

        res.json({ status: true, message: "Success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})

//__________DELETE_SCHEME________________
app.post('/Officer_delete_scheme', async (req, res) => {

    const { scheme_id } = req.body;
    await scheme_table.findOneAndDelete({ _id: scheme_id });


    res.json({ status: true, message: "Rejected" })

})

app.post('/view_one_scheme_info', async (req, res) => {

    const { schemeid } = req.body;
    console.log("view_one_scheme_info")
    const su = await scheme_table.findOne({ _id: schemeid });
    res.json({ status: true, message: "success", data: su })



})


app.post('/update_scheme', upload.single('image'), async (req, res) => {
    try {
        console.log("update_scheme", req.body)

        const { name, title, description, eligibilty,link, id } = req.body

        if (!req.file) {
            const reg = await scheme_table.findByIdAndUpdate({ _id: id }, { $set: { name: name, title: title,link:link, description: description, eligibilty: eligibilty } })
            reg.save()
            res.json({ status: true, message: "Success" })
        }
        else {
            var fn = `/uploads/${req.file.filename}`
            const reg = await scheme_table.findByIdAndUpdate({ _id: id }, { $set: { name: name, title: title, link:link,description: description, eligibilty: eligibilty, image: fn } })
            reg.save()
            res.json({ status: true, message: "Success" })
        }



        res.json({ status: true, message: "Success" })
    }
    catch (e) {
        console.log("======", e)

    }
})





//__________________VIEW_SUBSIDY___________________
app.post('/view_subsidy', async (req, res) => {

    try {
        console.log("view subsidy", req.body)


        const reg = await subsidy_table.find({}).populate("MACHINERY_id").populate("ORDER_DETAILS_id")

        console.log("--------------", reg)

        res.json({ status: true, message: "Success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})

app.post('/view_subsidy_bank_details', async (req, res) => {

    try {
        console.log("view_subsidy_bank_details", req.body)

        const {sid}=req.body
        const reg = await subsidy_table.find({_id:sid}).populate("ORDER_DETAILS_id")

        console.log("--------------", reg)

        res.json({ status: true, message: "Success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})

app.post('/Officer_Approve_subsidy_application', upload.single('image'), async (req, res) => {
    try {
        console.log("Officer_Approve_subsidy_application", req.body)
        const {subsidyid}=req.body

            const reg = await subsidy_table.findByIdAndUpdate({ _id: subsidyid }, { $set: { applicationstatus:"Approved" } })
            reg.save()
            res.json({ status: true, message: "Success" })
       
        res.json({ status: true, message: "Success" })
    }
    catch (e) {
        console.log("======", e)

    }
})

app.post('/Officer_Reject_subsidy_application', upload.single('image'), async (req, res) => {
    try {
        console.log("Officer_Reject_subsidy_application", req.body)
        const {subsidyid}=req.body
        
            const reg = await subsidy_table.findByIdAndUpdate({ _id: subsidyid }, { $set: { applicationstatus:"Rejected" } })
            reg.save()
            res.json({ status: true, message: "Success" })
       
        res.json({ status: true, message: "Success" })
    }
    catch (e) {
        console.log("======", e)

    }
})




//______________ADD_NOTIFICATION________________________________

app.post('/add_notification', async (req, res) => {
    try {
        console.log("add_notification", req.body)

        const { title, description, oid, id } = req.body


        const nt = notification_table({
            title: title,
            description: description,
            FARMER_id: id,
            OFFICER_id: oid,
            date: new Date().toString(),

        }).save()


        res.json({ status: true, message: "Success" })
    }
    catch (e) {
        console.log("======", e)

    }
})


app.post('/add_public_notification', async (req, res) => {
    try {
        console.log("add_public_notification", req.body)

        const { title, description, oid } = req.body


        const nt = PublicNotification({
            title: title,
            description: description,
            OFFICER_id: oid,
            date: new Date().toString(),

        }).save()


        res.json({ status: true, message: "Success" })
    }
    catch (e) {
        console.log("======", e)

    }
})





// ---------------------------------android----------------------------------------


app.post('/and_login', async (req, res) => {
    try {
        console.log("and_login", req.body)
        const { username, password } = req.body
        const log = await login_table.find({ username: username, password: password });
        if (log.length > 0) {
            if (log[0].type == "farmer") {
                const farmer = await farmer_table.find({ LOGIN_id: log[0]._id })
                console.log(farmer)
                if (farmer.length > 0) {
                    res.json({ status: "ok", message: "Success", lid: log[0]._id, fid: farmer[0]._id, type: "farmer", place: farmer[0].place } //farmer_id,login_id
                    )
                }
                else {
                    res.json({ status: false, message: "no" })
                }
            }
            else if (log[0].type == "user") {

                const user = await user_table.find({ LOGIN_id: log[0]._id })
                console.log(user)
                if (user.length > 0) {
                    res.json({ status: "ok", message: "Success", lid: log[0]._id, uid: user[0]._id, type: "user", place: user[0].place } //user_id,login_id
                    )
                }
                else {
                    res.json({ status: false, message: "no" })
                }
            } else {
                res.json({ status: false, message: "no" })
            }


        } else {
            console.log("xxx=====")
            res.json({ status: false, message: "no" })

        }


    }
    catch (e) {
        console.log("======", e)
        res.json({ status: false })
    }
})



app.post('/farmerregistration', upload.single('image'), async (req, res) => {
    try {
        console.log("farmer_registration", req.body);

        if (!req.file) {
            return res.json({ status: false, message: "Image upload failed" });
        }

        var fn = `/uploads/${req.file.filename}`; // Ensure image is stored in the correct path

        const { name, phone, gender, place, pin, post, username, password, adharno } = req.body;

        const ob = await login_table.find({ username: username });

        if (ob.length > 0) {
            return res.json({ status: true, message: "exist" });
        }

        const log = new login_table({
            username: username,
            password: password,
            type: "farmer"
        });

        await log.save(); // Save login details first

        const reg = new farmer_table({
            name: name,
            adharno: adharno,
            phone: phone,
            gender: gender,
            place: place,
            pin: pin,
            post: post,
            image: fn, // Store image path with "/uploads/"
            LOGIN_id: log._id
        });

        await reg.save(); // Save farmer details

        res.json({ status: true, message: "Success" });

    } catch (e) {
        console.log("======", e);
        res.status(500).json({ status: false, message: "Server Error" });
    }
});


app.post('/View_farmer_profile', async (req, res) => {
    try {

        const { lid } = req.body

        console.log("View_farmer_profile", req.body)

        const reg = await farmer_table.find({ LOGIN_id: lid })

        console.log("--------------", reg)

        res.json({ status: 'success', message: "Success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})

app.post('/view_one_farmer_profile_info', async (req, res) => {

    const { lid } = req.body;
    console.log("view_one_farmer_profile_info", req.body)

    const da = await farmer_table.findOne({ LOGIN_id: lid }).populate("LOGIN_id");

    console.log("res:", da)

    res.json({ status: "success", message: "success", data: da })



})


app.post('/update_farmer_profile', upload.single('image'), async (req, res) => {
    try {
        console.log("update_farmer_profile", req.body);

        const { name, adharno, phone, gender, place, pin, post, lid, username, password } = req.body;

        if (!lid) {
            return res.status(400).json({ status: "error", message: "Farmer ID (lid) is required" });
        }

        // Check if the username already exists for another user
        const existingUser = await login_table.findOne({ username: username, _id: { $ne: lid } });

        if (existingUser) {
            return res.json({ status: false, message: "Username already exists" });
        }

        let updateData = {
            name,
            adharno,
            phone,
            gender,
            place,
            pin,
            post
        };

        // If an image is uploaded, update the image path
        if (req.file) {
            updateData.image = `/uploads/${req.file.filename}`;
        }

        // Update farmer profile
        const farmerProfile = await farmer_table.findOneAndUpdate(
            { LOGIN_id: lid }, 
            { $set: updateData },
            { new: true }
        );

        if (!farmerProfile) {
            return res.status(404).json({ status: "error", message: `Farmer profile not found for LOGIN_id: ${lid}` });
        }

        // Update login credentials
        const loginUpdate = await login_table.findOneAndUpdate(
            { _id: lid },  
            { $set: { username, password } },
            { new: true }
        );

        if (!loginUpdate) {
            return res.status(404).json({ status: "error", message: `Login details not found for ID: ${lid}` });
        }

        res.json({ 
            status: "success", 
            message: "Farmer profile updated successfully", 
            data: { farmerProfile, loginDetails: loginUpdate } 
        });

    } catch (e) {
        console.error("❌ Error updating farmer profile:", e);
        res.status(500).json({ status: "error", message: "Internal server error" });
    }
});







app.post('/View_subsidy_products', async (req, res) => {
    try {
        const { fid } = req.body;
        console.log("View_subsidy_products", req.body);

        try {
            const orderDetails = await machinery_order_details_table.find()
                .populate({
                    path: 'ORDER_id', // Populate ORDER_id field
                    match: { FARMER_id: fid, status: 'Paid' }, // Filter orders by FARMER_id and STATUS
                })
                .populate("MACHINERY_id")
                .exec();

            // Remove entries where ORDER_id is null (i.e., orders that didn't match the filter criteria)
            const filteredOrderDetails = orderDetails.filter(detail => detail.ORDER_id !== null);

            console.log(filteredOrderDetails);
            res.json({ status: 'success', message: "Success", data: filteredOrderDetails });
        } catch (error) {
            console.error('Error fetching order details:', error);
            res.status(500).json({ status: 'error', message: 'Error fetching order details' });
        }
    } catch (e) {
        console.log("======", e);
        res.status(500).json({ status: 'error', message: 'Server error' });
    }
});

app.post('/Add_subsidy_farmer_details', upload.fields([
    { name: 'image', maxCount: 1 },
    { name: 'lrimage', maxCount: 1 }
]), async (req, res) => {
    try {
        console.log("Add_subsidy_farmer_details", req.body);

        if (!req.files || !req.files['image'] || !req.files['lrimage']) {
            return res.status(400).json({ status: "error", message: "Both images are required" });
        }

        // ✅ Corrected Image Paths
        const imagePath = `/uploads/${req.files['image'][0].filename}`;
        const lrImagePath = `/uploads/${req.files['lrimage'][0].filename}`;

        console.log(imagePath, lrImagePath);

        const { name, phone, gender, place, pin, post, dob, farmercategory, farmertype, adharno, fid, mid, oid, moamount } = req.body;

        const machineryAmountNum = parseFloat(moamount) || 0;
        const subsidyAmount = (machineryAmountNum * 40) / 100;

        console.log(subsidyAmount);

        const reg = new subsidy_table({
            FARMER_id: fid,
            MACHINERY_id: mid,
            ORDER_DETAILS_id: oid,
            name: name,
            adharno: adharno,
            phone: phone,
            gender: gender,
            place: place,
            pin: pin,
            post: post,
            dob: dob,
            farmcategory: farmercategory,
            farmtype: farmertype,
            date: new Date().toISOString().split("T")[0],
            applicationstatus: "Pending",
            image: imagePath,     // ✅ Corrected
            lrimage: lrImagePath, // ✅ Corrected
            subsidyamount: subsidyAmount,

            accname: "Null",
            ifsccode: "Null",
            bankname: "Null",
            accountno: "Null",
            passbookimage: "Null",
        });

        await reg.save();

        res.json({ status: "success", message: "Success", "id": reg._id });
    } catch (e) {
        console.error("Error:", e);
        res.status(500).json({ status: "error", message: "Internal server error" });
    }
});


app.post('/Add_subsidy_farmer_bank_details', upload.single('passbookimage'), async (req, res) => {
    try {
        console.log("Add_subsidy_farmer_bank_details", req.body);

        const { accname, ifsccode, bankname, accountno, id } = req.body;

        let updateData = {
            accname: accname,
            ifsccode: ifsccode,
            bankname: bankname,
            accountno: accountno
        };

        if (req.file) {
            updateData.passbookimage = `/uploads/${req.file.filename}`; // ✅ Corrected Image Path
        }

        await subsidy_table.findByIdAndUpdate(id, { $set: updateData });

        res.json({ status: true, message: "Success" });
    } catch (e) {
        console.error("====== Error:", e);
        res.status(500).json({ status: false, message: "Internal server error" });
    }
});



app.post('/farmer_view_subsidy_application', async (req, res) => {

    try {
        console.log("farmer_View_subsidy_application", req.body)
        const {fid}=req.body;

        const reg = await subsidy_table.find({FARMER_id:fid})

        console.log("--------------", reg)

        res.json({ status: "success", message: "Success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})

app.post('/farmer_view_subsidy_application_detailview', async (req, res) => {

    try {
        console.log("farmer_view_subsidy_application_detailview", req.body)
        const {sid}=req.body


        const reg = await subsidy_table.find({_id:sid})

        console.log("--------------", reg)

        res.json({ status: "success", message: "Success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})

app.post('/view_one_subsidy_info', async (req, res) => {

    const { sid } = req.body;
    console.log("view_one_subsidy_info",req.body)
    const ru = await subsidy_table.findOne({ _id: sid });
    console.log(ru)
    res.json({ status: "success", message: "success", data: ru })
})




app.post('/Update_subsidy_application', upload.fields([
    { name: 'image', maxCount: 1 },
    { name: 'lrimage', maxCount: 1 },
    { name: 'passbookimage', maxCount: 1 }
]), async (req, res) => {
    try {
        console.log("Request Body:", req.body);
        console.log("Uploaded Files:", req.files);

        const { name, phone, gender, place, pin, post, dob, farmercategory, farmertype, adharno, accname, ifsccode, bankname, accountno, sid } = req.body;

        if (!sid) {
            return res.status(400).json({ status: false, message: "Error: No ID provided" });
        }

        // Construct file paths correctly with '/uploads/'
        let updateData = {
            name, phone, gender, place, pin, post, dob, farmercategory, farmertype,
            adharno, accname, ifsccode, bankname, accountno,
            date: new Date().toISOString().split("T")[0]
        };

        if (req.files['image']) updateData.image = `/uploads/${req.files['image'][0].filename}`;
        if (req.files['lrimage']) updateData.lrimage = `/uploads/${req.files['lrimage'][0].filename}`;
        if (req.files['passbookimage']) updateData.passbookimage = `/uploads/${req.files['passbookimage'][0].filename}`;

        // Update MongoDB document
        const reg = await subsidy_table.findByIdAndUpdate(sid, { $set: updateData }, { new: true });

        if (!reg) {
            return res.status(404).json({ status: false, message: "Subsidy application not found" });
        }

        res.json({ status: true, message: "Update Successful", data: reg });
    } catch (e) {
        console.error("Error in update:", e);
        res.status(500).json({ status: false, message: "Internal Server Error" });
    }
});

//App_ViewScheme_______________

app.post('/app_view_scheme', async (req, res) => {

    try {
        console.log("app_view_scheme", req.body)

        const { place } = req.body

        const scheme = await scheme_table.find({}) .populate({
                path: 'OFFICER_id',
                match: { place: place }, // Filter officers by place
            })
            .exec();

        // Filter out machinery where no officer matched
        const filteredScheme = scheme.filter(m => m.OFFICER_id !== null);
        console.log(filteredScheme)

        console.log("--------------", scheme)

        res.json({ status: "true", message: "Success", data: filteredScheme })
    }
    catch (e) {
        console.log("======", e)

    }
})

app.post('/app_view_scheme_detail', async (req, res) => {

    try {
        console.log("app_view_scheme_detail", req.body)
        const{schemeid}=req.body


        const reg = await scheme_table.find({_id:schemeid})

        console.log("--------------", reg)

        res.json({ status: "true", message: "Success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})


//________view__notification________________________________

app.post('/view_notification', async (req, res) => {

    try {
        console.log("view_notification", req.body)
        const { fid } = req.body


        const reg = await notification_table.find({ FARMER_id: fid })

        console.log("--------------", reg)

        res.json({ status: "true", message: "Success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})

app.post('/view_public_notification', async (req, res) => {

    try {
        console.log("view_public_notification", req.body)



        const reg = await publicnotification_table.find({})

        console.log("--------------", reg)

        res.json({ status: "true", message: "Success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})
//_____________________________________App_View_Machinery_______________

app.post('/app_view_machinery', async (req, res) => {

    try {
        console.log("APP VIEW MACHINERY", req.body)

        const { place } = req.body

        // const reg = await machinery_table.find({})

        const machinery = await machinery_table.find()
            .populate({
                path: 'OFFICER_id',
                match: { place: place }, // Filter officers by place
            })
            .exec();

        // Filter out machinery where no officer matched
        const filteredMachinery = machinery.filter(m => m.OFFICER_id !== null);
        console.log(filteredMachinery)

        // console.log("--------------", reg)

        res.json({ status: "success", message: "success", data: filteredMachinery })
    }
    catch (e) {
        console.log("======", e)

    }
})
// 
// _________App__Machinery__Detail_view__________________________

app.post('/App_view_machinery_details', async (req, res) => {

    try {
        console.log("App_machinery_detail_view", req.body)
        const { mid } = req.body
        console.log(mid)

        const reg = await machinery_table.find({ _id: mid })

        console.log("--------------", reg)

        res.json({ status: "ok", message: "success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})

//________App_machinery__cart_________________________

app.post('/Add_machinery_cart', async (req, res) => {


    try {
        const { mid, quantity, fid } = req.body
        console.log("Add_Cart", req.body)

        console.log("order..................now", mid)
        const qt = await machinery_table.findOne({ _id: mid })


        if (parseInt(qt.quantity) >= parseInt(quantity)) {

            const final_quat = parseInt(qt.quantity - quantity)
            const quantityup = await machinery_table.findByIdAndUpdate({ _id: mid }, { $set: { quantity: final_quat } })
            quantityup.save()


            const ch1 = await machinery_order_table.find({ FARMER_id: fid, status: "cart" })
            if (ch1.length > 0) {
                const exist_amount = ch1[0].amount
                console.log("existing..................amount", exist_amount)

                const inv_price = parseInt(qt.price) * parseInt(quantity)

                const grand_total = parseInt(exist_amount) + (parseInt(qt.price) * parseInt(quantity))

                console.log("grand..................amount", grand_total)
                console.log("id..................amount", ch1[0]._id)

                const amountup = await machinery_order_table.findByIdAndUpdate({ _id: ch1[0]._id }, { $set: { amount: grand_total } })
                amountup.save()

                const modt = machinery_order_details_table({
                    ORDER_id: ch1[0]._id,
                    MACHINERY_id: mid,
                    quantity: quantity,
                    date: new Date().toISOString().split("T")[0],
                    total_amount: inv_price

                }).save()

            }
            else {

                const machinery = await machinery_table.findOne({ _id: mid }).populate('OFFICER_id')

                const am = machinery.price
                const total = am * quantity

                console.log(total + "------------------------------------")

                const ob = machinery_order_table({
                    FARMER_id: fid,
                    date: new Date().toISOString().split("T")[0],
                    amount: total,
                    status: "cart",

                })
                ob.save()
                // console.log(ob._id + "------------------------------------jkjkjkj")

                const mod = machinery_order_details_table({
                    ORDER_id: ob._id,
                    MACHINERY_id: mid,
                    quantity: quantity,
                    date: new Date().toISOString().split("T")[0],
                    total_amount: total


                }).save()
            }
            res.json({ status: true, message: "success" })
        } else {
            res.json({ status: true, message: "out of stock" })
        }
        console.log("end")




    }
    catch (errr) {
        console.log(errr)
        res.json({ status: false, message: "error" })
        console.log('error')

    }
})

app.post('/app_view_Machinery_cart', async (req, res) => {

    try {
        console.log("view_cart_machinery", req.body)
        const { fid } = req.body


        const reg = await machinery_order_table.findOne({ FARMER_id: fid, status: "cart" })

        console.log("--------------", reg)
        const data = await machinery_order_details_table.find({
            ORDER_id: reg._id,
            // $ne stands for "not equal"
        }).populate("MACHINERY_id");
        var ls = []

        for (const item of data) {




            ls.push({ "_id": item._id, "mname": item.MACHINERY_id.name, "quantity": item.quantity, "date": item.date, "total_amount": item.total_amount, "image": item.MACHINERY_id.image })

        }

        res.json({ status: "success", message: "Success", data: ls, "oid": reg._id })
    }
    catch (e) {
        console.log("======", e)

    }
})

app.post('/farmer_delete_machinery_cart', async (req, res) => {
    try {
        console.log("farmer_delete_machinery_cart", req.body)


        const { omid } = req.body

       
        const ob=await machinery_order_details_table.findOne({ _id: omid });
        const selqty=ob.quantity
        const selamt=ob.total_amount

        const prob=await machinery_table.findOne({_id:ob.MACHINERY_id})
        const prqty=prob.quantity

        const totalqty=selqty+prqty
        const finalqnty = await machinery_table.findByIdAndUpdate({ _id: ob.MACHINERY_id }, { $set: {quantity: totalqty } })
        finalqnty.save()

        console.log("Fq",finalqnty)

        const ord=await machinery_order_table.findOne({_id:ob.ORDER_id})

        const ordamount=ord.amount

        const divamount=ordamount-selamt

        const finalamount = await machinery_order_table.findByIdAndUpdate({ _id:ob.ORDER_id }, { $set: {amount: divamount } })
        finalamount.save()
        console.log("famount",finalamount)
        await machinery_order_details_table.findOneAndDelete({ _id: omid });

        res.json({ status: "ok", message: "Success" })
    }
    catch (e) {
        console.log("======", e)

    }
})


//________App_machinery__Order_________________________For Direct Order

app.post('/Add_machinery_order', async (req, res) => {


    try {
        const { mid, quantity, fid } = req.body
        console.log("Add_order", req.body)

        const qt = await machinery_table.findOne({ _id: mid })

        if (parseInt(qt.quantity) >= parseInt(quantity)) {
            const final_quat = parseInt(qt.quantity - quantity)
            const quantityup = await machinery_table.findByIdAndUpdate({ _id: mid }, { $set: { quantity: final_quat } })
            quantityup.save()

            const machinery = await machinery_table.findOne({ _id: mid }).populate('OFFICER_id')

            const am = machinery.price
            const total = am * quantity

            console.log(total + "------------------------------------")

            const ob = machinery_order_table({
                FARMER_id: fid,
                date: new Date().toISOString().split("T")[0],
                amount: total,
                status: "Ordering",



            })
            ob.save()
            console.log("ob====", ob)

            const mod = await machinery_order_details_table({
                ORDER_id: ob._id,
                MACHINERY_id: mid,
                quantity: quantity,
                date: new Date().toISOString().split("T")[0],
                total_amount: total
            }).save();

            console.log("mod", mod);



            res.json({ status: "success", message: "success", oid: ob._id })
        }
        else {
            res.json({ status: "no", message: "no" })
        }
    }
    catch (errr) {
        console.log(errr)
        res.json({ status: false, message: "error" })
        console.log('error')

    }
})


//CART__PAYMENT
app.post('/Farmer_machinery_payment', async (req, res) => {
    try {
        console.log("Farmer_machinery_payment")
        const { oid, shipping_Address, amount, mid } = req.body;
        console.log(req.body)
        const da = await machinery_order_table.findOneAndUpdate({ _id: oid }, { $set: { shipping_address: shipping_Address, payment_status: "Paid", status: "Paid" } });
        res.json({ status: "success", message: "success", data: da })
        console.log(da)

        const pt = await payment_table({
            amount: amount,
            status: "Paid",
            ORDER_id: oid,
            date: new Date().toISOString().split("T")[0],
        })
        res.json({ status: "success", message: "success" })
    }
    catch (e) {
        console.log("Error", e)
    }
})

app.post('/Farmer_machinery_order_payment', async (req, res) => {
    try {
        console.log("Farmer_machinery_order_payment")
        const { oid, amount, shipping_Address, } = req.body;
        console.log(req.body)
        const da = await machinery_order_table.findOneAndUpdate({ _id: oid }, { $set: { shipping_address: shipping_Address, payment_status: "Paid", status: "Paid" } });
        res.json({ status: true, message: "success", data: da })

        const pt = await payment_table({
            amount: amount,
            status: "Paid",
            ORDER_id: oid,
            date: new Date().toISOString().split("T")[0],
        })
        console.log(pt)
    }
    catch (e) {
        console.log("Error", e)
    }
})


app.post('/farmer_view_machinery_order', async (req, res) => {

    try {
        console.log("farmer_view_machinery_order", req.body)
        const {fid}=req.body


        const reg = await machinery_order_table.find({FARMER_id:fid})

        console.log("--------------", reg)

        res.json({ status: "success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})

app.post('/farmer_view_machinery_order_details', async (req, res) => {


    try {
        console.log("farmer_view_machinery_order_detail", req.body)
        const { moid } = req.body


        const reg = await machinery_order_details_table.find({ ORDER_id: moid }).populate("MACHINERY_id")

        console.log("--------------", reg)

        res.json({ status: "success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})



//..................App___Plants__________________________________
app.post('/app_view_plant', async (req, res) => {

    try {
        console.log("APP VIEW PLANT", req.body)


        const { place } = req.body
        console.log(place)
        const plant = await plant_table.find()
            .populate({
                path: 'OFFICER_id',
                match: { place: place }, // Filter officers by place
            })
            .exec();

        // Filter out machinery where no officer matched
        const filteredPlant = plant.filter(p => p.OFFICER_id !== null);
        console.log(filteredPlant)

        // console.log("--------------", reg)

        res.json({ status: "success", message: "success", data: filteredPlant })
    }
    catch (e) {
        console.log("======", e)

    }
})
// _________App__Plant__Detail_view__________________________

app.post('/app_view_plant_detail', async (req, res) => {

    try {
        console.log("App_plant_detail_view", req.body)
        const { plid } = req.body
        console.log(plid)

        const reg = await plant_table.find({ _id: plid })

        console.log("--------------", reg)

        res.json({ status: "ok", message: "success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})

//________App_Plant__cart_________________________

app.post('/Add_plant_cart', async (req, res) => {

    console.log("clicked")
    try {
        const { plid, quantity, fid } = req.body
        console.log("Plant_Add_Cart", req.body)

        console.log("order..................now", plid)
        const qt = await plant_table.findOne({ _id: plid })

        console.log(qt.quantity + "order less" + quantity)
        if (parseInt(qt.quantity) >= parseInt(quantity)) {

            const final_quat = parseInt(qt.quantity - quantity)
            const quantityup = await plant_table.findByIdAndUpdate({ _id: plid }, { $set: { quantity: final_quat } })
            quantityup.save()


            const ch1 = await plant_order_table.find({ FARMER_id: fid, status: "cart" })
            if (ch1.length > 0) {
                const exist_amount = ch1[0].amount
                console.log("existing..................amount", exist_amount)

                const inv_price = parseInt(qt.price) * parseInt(quantity)

                const grand_total = parseInt(exist_amount) + (parseInt(qt.price) * parseInt(quantity))

                console.log("grand..................amount", grand_total)
                console.log("id..................amount", ch1[0]._id)

                const amountup = await plant_order_table.findByIdAndUpdate({ _id: ch1[0]._id }, { $set: { amount: grand_total } })
                amountup.save()

                const podt = plant_order_details_table({
                    ORDER_id: ch1[0]._id,
                    PLANT_id: plid,
                    quantity: quantity,
                    date: new Date().toISOString().split("T")[0],
                    total_amount: inv_price

                }).save()

            }
            else {

                const plant = await plant_table.findOne({ _id: plid }).populate('OFFICER_id')

                const am = plant.price
                const total = am * quantity

                console.log(total + "------------------------------------")

                const ob = plant_order_table({
                    FARMER_id: fid,
                    date: new Date().toISOString().split("T")[0],
                    amount: total,
                    status: "cart",

                })
                ob.save()
                // console.log(ob._id + "------------------------------------jkjkjkj")

                const pod = plant_order_details_table({
                    ORDER_id: ob._id,
                    PLANT_id: plid,
                    quantity: quantity,
                    date: new Date().toISOString().split("T")[0],
                    total_amount: total


                }).save()
            }
            res.json({ status: true, message: "success" })
        } else {
            res.json({ status: true, message: "out of stock" })
        }
        console.log("end")




    }
    catch (errr) {
        console.log(errr)
        res.json({ status: false, message: "error" })
        console.log('error')

    }
})

app.post('/app_view_plant_cart', async (req, res) => {

    try {
        console.log("view_plant_cart", req.body)
        const { fid } = req.body


        const reg = await plant_order_table.findOne({ FARMER_id: fid, status: "cart" })

        console.log("--------------", reg)
        const data = await plant_order_details_table.find({ ORDER_id: reg._id }).populate("PLANT_id")
        console.log(data)

        var ls = []
        for (const item of data) {

            ls.push({ "_id": item._id, "plname": item.PLANT_id.name, "quantity": item.quantity, "date": item.date, "total_amount": item.total_amount, "image": item.PLANT_id.image })

        }

        console.log(ls)

        res.json({ status: "success", message: "Success", data: ls, poid: reg.id })
    }
    catch (e) {
        console.log("======", e)

    }
})

app.post('/farmer_delete_plant_cart', async (req, res) => {
    try {
        console.log("farmer_delete_plant_cart", req.body)


        const { poid } = req.body

       
        const ob=await plant_order_details_table.findOne({ _id: poid });
        const selqty=ob.quantity
        const selamt=ob.total_amount

        const prob=await plant_table.findOne({_id:ob.PLANT_id})
        const prqty=prob.quantity

        const totalqty=selqty+prqty
        const finalqnty = await plant_table.findByIdAndUpdate({ _id: ob.PLANT_id }, { $set: {quantity: totalqty } })
        finalqnty.save()

        console.log("Fq",finalqnty)

        const ord=await plant_order_table.findOne({_id:ob.ORDER_id})

        const ordamount=ord.amount

        const divamount=ordamount-selamt

        const finalamount = await plant_order_table.findByIdAndUpdate({ _id:ob.ORDER_id }, { $set: {amount: divamount } })
        finalamount.save()
        console.log("famount",finalamount)
        await plant_order_details_table.findOneAndDelete({ _id: poid });

        res.json({ status: "ok", message: "Success" })
    }
    catch (e) {
        console.log("======", e)

    }
})


//For CART PLANT BOOKING
app.post('/add_plant_booking', async (req, res) => {
    try {
        const { poid } = req.body
        const pb = await plant_order_table.findOneAndUpdate({ _id: poid }, { $set: { status: "Booked" } });
        res.json({ status: "success", message: "success", data: pb })

    } catch (e) {
        console.log("======", e)
    }
})


//________App_palnt__Order_________________________For Direct Order

app.post('/Add_plant_order', async (req, res) => {


    try {
        const { plid, quantity, fid } = req.body
        console.log("Add_order", req.body)

        const qt = await plant_table.findOne({ _id: plid })

        if (parseInt(qt.quantity) >= parseInt(quantity)) {
            const final_quat = parseInt(qt.quantity - quantity)
            const quantityup = await plant_table.findByIdAndUpdate({ _id: plid }, { $set: { quantity: final_quat } })
            quantityup.save()

            const plant = await plant_table.findOne({ _id: plid }).populate('OFFICER_id')

            const am = plant.price
            const total = am * quantity

            console.log(total + "------------------------------------")

            const ob = plant_order_table({
                FARMER_id: fid,
                date: new Date().toISOString().split("T")[0],
                amount: total,
                status: "Booked",


            })
            ob.save()

            const plod = plant_order_details_table({
                ORDER_id: ob._id,
                PLANT_id: plid,
                quantity: quantity,
                date: new Date().toISOString().split("T")[0],
                total_amount: total


            }).save()
        }
        res.json({ status: "success", message: "success" })
    }
    catch (errr) {
        console.log(errr)
        res.json({ status: false, message: "error" })
        console.log('error')

    }
})


app.post('/farmer_view_plant_order', async (req, res) => {

    try {
        console.log("farmer_view_plant_order", req.body)
        const {fid}=req.body


        const reg = await plant_order_table.find({FARMER_id:fid})

        console.log("--------------", reg)

        res.json({ status: "success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})


app.post('/farmer_view_plant_order_details', async (req, res) => {

    try {
        console.log("farmer_view_plant_order_details", req.body)
        const { poid } = req.body


        const reg = await plant_order_details_table.find({ ORDER_id: poid }).populate("PLANT_id")

        console.log("--------------", reg)

        res.json({ status: "ok", data: reg })
    }
    catch (e) {
        PLANT_id
        console.log("======", e)

    }
})


//____________ADD_FEEDBACK&RATING_PLANTS______________
app.post('/add_feedback', async (req, res) => {
    try {
        console.log("add_plant_feedback", req.body)

        const { rating, feedback, id, plant_id } = req.body



        const ft = feedback_table({

            FARMER_id: id,
            PLANT_id: plant_id,
            feedback: feedback,
            rating: rating,
            date: new Date().toISOString().split("T")[0],

        }).save()


        res.json({ status: true, message: "Success" })
    }
    catch (e) {
        console.log("======", e)

    }
})


//__________App_Sent_Doubt__________
app.post('/add_doubt', async (req, res) => {
    try {
        console.log("add doubt", req.body)

        const { question, description, officerid, fid } = req.body



        const dt = doubt_table({
            FARMER_id: fid,
            OFFICER_id: officerid,
            question: question,
            description: description,
            reply: "pending"


        }).save()


        res.json({ status: "success", message: "Success" })
    }
    catch (e) {
        console.log("======", e)

    }
})

app.post('/add_doubt_reply', async (req, res) => {
    try {
        console.log("add_doubt_reply", req.body)

        const { reply, id } = req.body



        const reg = await doubt_table.findByIdAndUpdate({ _id: id }, { $set: { reply: reply } })
        reg.save()


        res.json({ status: "success", message: "Success" })
    }
    catch (e) {
        console.log("======", e)

    }
})

app.post('/app_view_doubt', async (req, res) => {

    try {
        console.log("%%%%%%%%%%%%%%%%%% view con", req.body)
        const { officerid, fid } = req.body;


        const reg = await doubt_table.find({ FARMER_id: fid, OFFICER_id: officerid })

        console.log("--------------", reg)

        res.json({ status: "success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})

//___________________APP__ADD_complaint__________________________

app.post('/farmer_add_complaint', async (req, res) => {
    try {
        console.log("add complaint", req.body)

        const { title, description, fid } = req.body



        const ct = complaint_table({
            FARMER_id: fid,
            title: title,
            date: new Date().toISOString().split("T")[0],
            description: description,
            reply: "pending"


        }).save()


        res.json({ status: "success", message: "Success" })
    }
    catch (e) {
        console.log("======", e)

    }
})



app.post('/farmer_view_complaint', async (req, res) => {

    try {
        console.log("farmer_view_complaint", req.body)
        const { fid } = req.body

        const reg = await complaint_table.find({ FARMER_id: fid })

        console.log("--------------", reg)

        res.json({ status: "success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})

app.post('/add_system_feedback', async (req, res) => {
    try {
        console.log("add system feed back", req.body)

        const { feedback, rating, lid } = req.body



        const ct = systemfeedback_table({
            LOGIN_id: lid,
            feedback: feedback,
            date: new Date().toISOString().split("T")[0],
            rating: rating,



        }).save()


        res.json({ status: "success", message: "Success" })
    }
    catch (e) {
        console.log("======", e)

    }
})

//______APP_Add_product____________

app.post('/farmer_add_product', upload.single('image'), async (req, res) => {
    try {
        console.log("Farmer add product", req.body)
        var fn = `/uploads/${req.file.filename}`

        const { name, category, description, price, quantity, fid } = req.body



        const pt = product_table({
            name: name,
            category: category,
            price: price,
            description: description,
            quantity: quantity,
            image: fn,
            FARMER_id: fid



        }).save()


        res.json({ status: "Success", message: "Success" })
    }
    catch (e) {
        console.log("======", e)

    }
})

app.post('/app_view_product', async (req, res) => {

    try {
        console.log("app_view_product", req.body)
        const{fid}=req.body


        const reg = await product_table.find({FARMER_id:fid})

        console.log("--------------", reg)

        res.json({ status: "success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})

// _________App__Product__Detail_view__________________________

app.post('/app_view_product_detail', async (req, res) => {

    try {
        console.log("app_view_product_detail", req.body)
        const { prid } = req.body
        console.log(prid)

        const reg = await product_table.find({ _id: prid })

        console.log("--------------", reg)

        res.json({ status: "ok", message: "success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})

app.post('/Farmer_delete_product', async (req, res) => {

    const { prid } = req.body;
    await product_table.findOneAndDelete({ _id: prid });


    res.json({ status: "ok", message: "Deleted" })

})


//______________Product_UPDATE___________________

app.post('/farmer_view_one_product_info', async (req, res) => {

    const { prid } = req.body;
    console.log("farmer_view_one_product_info")
    const pru = await product_table.findOne({ _id: prid });

    console.log(pru.name)
    res.json({ status: "ok", message: "success", name: pru.name, category: pru.category, price: pru.price, description: pru.description, quantity: pru.quantity, image: pru.image })



})


app.post('/farmer_update_product', upload.single('image'), async (req, res) => {
    try {
        console.log("update_product", req.body)

        const { name, category, price, description, quantity, id } = req.body
        console.log(id)

        if (!req.file) {
            const reg = await product_table.findByIdAndUpdate({ _id: id }, { $set: { name: name, category: category, price: price, description: description, quantity: quantity } })
            reg.save()
            res.json({ status: true, message: "Success" })
        }
        else {
            var fn = `/uploads/${req.file.filename}`
            const reg = await product_table.findByIdAndUpdate({ _id: id }, { $set: { name: name, category: category, price: price, description: description, quantity: quantity, image: fn } })
            reg.save()
            res.json({ status: true, message: "Success" })
        }



        res.json({ status: "ok", message: "Success" })
    }
    catch (e) {
        console.log("======", e)

    }
})

app.post('/farmer_view_product_order', async (req, res) => {
    try {
        console.log("farmer_view_product_order", req.body);
        const { fid } = req.body;

        // Fetch all product orders and populate necessary fields
        const reg = await Productorderdetails
            .find({})
            .populate("PRODUCT_id")
            .populate({
                path: "PRODUCT_ORDER_id",
                populate: { path: "USER_id" },
            });

        // Filter orders where:
        // - The product belongs to the farmer (FARMER_id matches fid)
        // - The status inside PRODUCT_ORDER_id is "paid"
        const filteredData = reg.filter(order => 
            order.PRODUCT_id?.FARMER_id?.toString() === fid &&
            order.PRODUCT_ORDER_id?.status === "Paid"
        );

        console.log(filteredData);
        res.json({ status: "success", message: "Success", data: filteredData });
    } catch (e) {
        console.log("======", e);
        res.status(500).json({ status: "error", message: "Something went wrong" });
    }
});


app.post('/farmer_view_product_order_details', async (req, res) => {


    try {
        console.log("farmer_view_product_order_detail", req.body)
        const { poid } = req.body


        const reg = await Productorderdetails.find({ PRODUCT_ORDER_id: poid }).populate("PRODUCT_id")

        console.log("--------------", reg)

        res.json({ status: "success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})




//______APP_Add_Rentals____________

app.post('/farmer_add_rentals', upload.single('image'), async (req, res) => {
    try {
        console.log("Farmer add rentals", req.body)
        var fn = `/uploads/${req.file.filename}`

        const { name, category, description, price, quantity, place, phone, fid } = req.body



        const pt = rentalequipment_table({
            name: name,
            category: category,
            price: price,
            description: description,
            quantity: quantity,
            place: place,
            phone: phone,
            image: fn,
            FARMER_id: fid
        }).save()
        console.log(">>>>>>>>>>>>>>>>>", pt)

        res.json({ status: "ok", message: "Success" })
    }
    catch (e) {
        console.log("======", e)

    }
})

app.post('/farmer_view_my_rentals', async (req, res) => {

    const { fid } = req.body;

    try {
        console.log("farmer_view_my_rentals", req.body)


        const reg = await rentalequipment_table.find({ FARMER_id: fid })

        console.log("--------------", reg)

        res.json({ status: "ok", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})


app.post('/farmer_my_rental_detail_view', async (req, res) => {

    try {
        console.log("farmer_my_rental_detail_view", req.body)
        const { mrid } = req.body
        console.log(mrid)

        const reg = await rentalequipment_table.find({ _id: mrid })

        console.log("--------------", reg)

        res.json({ status: "ok", message: "success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})

app.post('/Farmer_delete_rental', async (req, res) => {

    console.log("DELETE RENTAL", req.body)
    const { mrid } = req.body;
    await rentalequipment_table.findOneAndDelete({ _id: mrid });


    res.json({ status: "ok", message: "success" })

})


//______________Rental_UPDATE___________________

app.post('/farmer_view_one_rental_info', async (req, res) => {

    const { mrid } = req.body;
    console.log("farmer_view_one_rental_info",req.body)
    const ru = await rentalequipment_table.findOne({ _id: mrid });
    console.log(ru)
    res.json({ status: "success", message: "success", data: ru })



})




app.post('/farmer_update_rental', upload.single('image'), async (req, res) => {
    try {
        console.log("update_rental", req.body)

        const { name, category, description, price, quantity, place, phone, mrid } = req.body

        if (!req.file) {
            const reg = await rentalequipment_table.findByIdAndUpdate({ _id: mrid }, { $set: { name: name,
                category: category,
                price: price,
                description: description,
                quantity: quantity,
                place: place,
                phone: phone } })
            reg.save()
            res.json({ status: true, message: "Success" })
        }
        else {
            var fn = `/uploads/${req.file.filename}`
            const reg = await rentalequipment_table.findByIdAndUpdate({ _id: mrid }, { $set: { name: name,
                category: category,
                price: price,
                description: description,
                quantity: quantity,
                place: place,
                phone: phone,
                image: fn} })
            reg.save()
            res.json({ status: true, message: "Success" })
        }



        res.json({ status: "Success", message: "Success" })
    }
    catch (e) {
        console.log("======", e)

    }
})

//___________Rental booking

app.post('/farmer_view_rentals', async (req, res) => {


    try {
        console.log("farmer_view_rentals", req.body)
        const{fid}=req.body


        const reg = await rentalequipment_table.find({ FARMER_id: { $ne: fid } });


        console.log("--------------", reg)

        res.json({ status: "ok", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})


app.post('/farmer_add_rental_Order', async (req, res) => {
    try {
        const { rentalid, quantity, fid, fromdate, todate } = req.body;
        console.log("Rental Booking", req.body);

        const qt = await rentalequipment_table.findOne({ _id: rentalid });

        if (!qt) {
            return res.json({ status: false, message: "Rental equipment not found" });
        }

        if (parseInt(qt.quantity) >= parseInt(quantity)) {
            const final_quat = parseInt(qt.quantity) - parseInt(quantity);

            // Update quantity
            await rentalequipment_table.findByIdAndUpdate(
                rentalid,
                { $set: { quantity: final_quat } },
                { new: true }
            );

            // Convert and normalize dates to midnight
            const fromDateObj = new Date(fromdate);
            const toDateObj = new Date(todate);
            
          
            // Ensure both dates are set to local midnight to prevent shifts
            fromDateObj.setUTCHours(0, 0, 0, 0);
            toDateObj.setUTCHours(0, 0, 0, 0);
            
            // Calculate the total days correctly
            const timeDiff = toDateObj.getTime() - fromDateObj.getTime();
            const totalDays = Math.ceil(timeDiff / (1000 * 60 * 60 * 24));
            
            console.log("From Date (ISO):", fromDateObj.toISOString());
            console.log("To Date (ISO):", toDateObj.toISOString());
            console.log("Total Days:", totalDays);

            if (totalDays <= 0) {
                return res.json({ status: false, message: "Invalid date range" });
            }

            // Calculate total amount
            const perday_amount = parseInt(qt.price) * parseInt(quantity);
            const total_amount = perday_amount * totalDays;

            // Save rental request
            const rrt = new rentrequest_table({
                FARMER_id: fid,
                RENT_EQP_ID: rentalid,
                quantity: quantity,
                from_date: fromDateObj,
                to_date: toDateObj,
                amount: total_amount,
                status: "pending"
            });

            console.log("Rental Request Object:", rrt);

            await rrt.save();

            return res.json({ status: "ok", message: "success", total_amount });
        } else {
            return res.json({ status: false, message: "Out of stock" });
        }
    } catch (err) {
        console.error("Error:", err);
        return res.json({ status: false, message: "error" });
    }
});


app.post('/farmer_view_rent_requests', async (req, res) => {

    try {
        console.log("farmer_view_rent_requests", req.body)

        const{fid}=req.body


        const reg = await rentrequest_table
        .find({}).populate("FARMER_id")
        .populate({
            path: "RENT_EQP_ID",
            populate: { path: "FARMER_id" },
        });
    
    const filteredData = reg.filter(order => order.RENT_EQP_ID?.FARMER_id._id?.toString() === fid);
    
    console.log("filteredData",filteredData);
    
      
    //   const filteredData = reg.filter(order => order.FARMER_id?.toString() === fid);
      
      console.log("reg_______",reg);
      res.json({ status: "success", message: "Success", data: filteredData });
    }
    catch (e) {
        console.log("======", e)

    }
})

app.post('/Farmer_approve_rental', async (req, res) => {
    try {
        console.log("Farmer_approve_rental", req.body)

        const { mrid } = req.body


        const reg = await rentrequest_table.findByIdAndUpdate({ _id: mrid }, { $set: { status: "Approved" } })
        reg.save()
        res.json({ status: "success", message: "Success" })
        console.log(reg)
    }
    catch (e) {
        console.log("======", e)

    }
})

app.post('/Farmer_reject_rental', async (req, res) => {
    try {
        console.log("Farmer_reject_rental", req.body)

        const { mrid } = req.body


        const reg = await rentrequest_table.findByIdAndUpdate({ _id: mrid }, { $set: { status: "Rejected" } })
        reg.save()
        res.json({ status: "success", message: "Success" })
        console.log(reg)
    }
    catch (e) {
        console.log("======", e)

    }
})

app.post('/Farmer_cancel_rent_request', async (req, res) => {

    console.log("Farmer_cancel_rent_request", req.body)
    const { mrid } = req.body;
    await rentrequest_table.findOneAndDelete({ _id: mrid });


    res.json({ status: "success", message: "Deleted" })

})


app.post('/farmer_view_rent_orders', async (req, res) => {

    try {
        console.log("farmer_view_rent_orders", req.body)
        const {fid}=req.body


        const reg = await rentrequest_table.find({FARMER_id:fid}).populate("RENT_EQP_ID")

        console.log("--------------", reg)

        res.json({ status: "success", message: "Success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})




app.post('/app_view_officer', async (req, res) => {


    try {
        console.log("app_view_officer", req.body)


        const reg = await officer_table.find({})

        console.log("--------------", reg)

        res.json({ status: "success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})

app.post('/View_rental_farmer_profile', async (req, res) => {
    try {
        const { mrid } = req.body;
        console.log("View_rental_farmer_profile Received mrid:", mrid);

        // Find rental equipment by its _id and populate farmer details
        const reg = await rentalequipment_table.findOne({ _id: mrid }).populate('FARMER_id');

        if (!reg) {
            return res.status(404).json({ status: 'error', message: "Rental equipment not found" });
        }

        console.log("Fetched Data with Farmer:", reg);

        res.json({ status: 'success', message: "Success", data: reg });
    } catch (e) {
        console.error("Error:", e);
        res.status(500).json({ status: 'error', message: "Internal Server Error" });
    }
});

app.post('/View_rental_requested_farmer_profile', async (req, res) => {
    try {
        const { mrid } = req.body;
        console.log("View_rental_requested_farmer_profile Received mrid:", mrid);

        // Find rental equipment by its _id and populate farmer details
        const reg = await rentrequest_table.findOne({ _id: mrid }).populate('FARMER_id');

        if (!reg) {
            return res.status(404).json({ status: 'error', message: "Rental equipment not found" });
        }

        console.log("Fetched Data with Farmer:", reg);

        res.json({ status: 'success', message: "Success", data: reg });
    } catch (e) {
        console.error("Error:", e);
        res.status(500).json({ status: 'error', message: "Internal Server Error" });
    }
});



app.post('/farmer_add_post', upload.single('image'), async (req, res) => {
    try {
        console.log("Farmer add post", req.body)
        var fn = `/uploads/${req.file.filename}`

        const { description, fid } = req.body



        const pt = post_table({

            description: description,
            image: fn,
            FARMER_id: fid,
            date: new Date().toISOString().split("T")[0],


        }).save()


        res.json({ status: "Success", message: "Success" })
    }
    catch (e) {
        console.log("======", e)

    }
})

app.post('/farmer_view_post', async (req, res) => {
    try {
        console.log("farmer_view_post", req.body);

        const { fid } = req.body;

        // Use .populate() to get full farmer details
        const reg = await post_table.find({ FARMER_id: { $ne: fid } })
            .populate('FARMER_id', 'name') // Populate only the 'name' field

        console.log("--------------", reg);

        res.json({ status: "success", data: reg });
    } catch (e) {
        console.log("======", e);
        res.json({ status: "error", message: "Failed to fetch posts" });
    }
});



app.post('/farmer_view_my_post', async (req, res) => {

    try {
        console.log("farmer_view_my_post", req.body)

        const {fid}=req.body;

        const reg = await post_table.find({FARMER_id:fid})

        console.log("--------------", reg)

        res.json({ status: "success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})

app.post('/farmer_add_postlike', async (req, res) => {
    try {
        console.log("Farmer add postlike", req.body)


        const { likes, fid, postId } = req.body



        const pt = postlike_table({
            like: likes,
            FARMER_id: fid,
            POST_id: postId,

        }).save()

        res.json({ status: "ok", message: "Success" })
    }
    catch (e) {
        console.log("======", e)

    }
})



app.post('/farmer_delete_post', async (req, res) => {
    try {
        console.log("farmer_delete_post", req.body)


        const { postId } = req.body

        await post_table.findOneAndDelete({ _id: postId });

        res.json({ status: "ok", message: "Success" })
    }
    catch (e) {
        console.log("======", e)

    }
})

app.post('/farmer_add_comment', async (req, res) => {
    try {
        console.log("Farmer add comment", req.body)


        const { comment, fid, postId } = req.body



        const pt = comment_table({
            comment: comment,
            FARMER_id: fid,
            POST_id: postId,
            date: new Date().toISOString().split("T")[0],

        }).save()

        res.json({ status: "ok", message: "Success" })
    }
    catch (e) {
        console.log("======", e)

    }
})
app.post('/farmer_view_comment', async (req, res) => {

    try {
        console.log("farmer_view_comment", req.body)
        const { postId } = req.body;

        const reg = await comment_table.find({ POST_id: postId }).populate("FARMER_id")

        console.log("--------------", reg)

        res.json({ status: "success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})





//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++

app.post('/userregistration', upload.single('image'), async (req, res) => {
    try {
        console.log("user_registration", req.body);

        if (!req.file) {
            return res.json({ status: false, message: "Image upload failed" });
        }

        var fn = `/uploads/${req.file.filename}`; // Ensure the correct image path format

        const { name, phone, gender, post, place, pin, username, password } = req.body;

        const ob = await login_table.find({ username: username });

        if (ob.length > 0) {
            return res.json({ status: true, message: "exist" });
        }

        const log = new login_table({
            username: username,
            password: password,
            type: "user"
        });

        await log.save(); // Save login details first

        const reg = new user_table({
            name: name,
            phone: phone,
            gender: gender,
            post: post,
            place: place,
            pin: pin,
            image: fn, // Store image path with "/uploads/"
            LOGIN_id: log._id
        });

        await reg.save(); // Save user details

        res.json({ status: true, message: "Success" });

    } catch (e) {
        console.log("======", e);
        res.status(500).json({ status: false, message: "Server Error" });
    }
});

app.post('/View_user_profile', async (req, res) => {
    try {

        const { lid } = req.body

        console.log("View_user_profile", req.body)

        const reg = await user_table.find({ LOGIN_id: lid })

        console.log("--------------", reg)

        res.json({ status: 'success', message: "Success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})

app.post('/view_one_user_profile_info', async (req, res) => {

    const { lid } = req.body;
    console.log("view_one_user_profile_info", req.body)

    const da = await user_table.findOne({ LOGIN_id: lid }).populate("LOGIN_id");

    console.log("res:", da)

    res.json({ status: "success", message: "success", data: da })
})

app.post('/update_user_profile', upload.single('image'), async (req, res) => {
    try {
        console.log("update_user_profile", req.body);

        const { name, phone, gender, place, pin, post, lid, username, password } = req.body;

        if (!lid) {
            return res.status(400).json({ status: "error", message: "User ID (lid) is required" });
        }

        // Check if the username already exists for another user
        const existingUser = await login_table.findOne({ username: username, _id: { $ne: lid } });

        if (existingUser) {
            return res.json({ status: false, message: "Username already exists" });
        }

        let updateData = {
            name,
            phone,
            gender,
            place,
            pin,
            post
        };

        // If an image is uploaded, update the image path
        if (req.file) {
            updateData.image = `/uploads/${req.file.filename}`;
        }

        // Update user profile
        const userProfile = await user_table.findOneAndUpdate(
            { LOGIN_id: lid }, 
            { $set: updateData },
            { new: true }
        );

        if (!userProfile) {
            return res.status(404).json({ status: "error", message: `User profile not found for LOGIN_id: ${lid}` });
        }

        // Update login table with username and password
        const loginUpdate = await login_table.findOneAndUpdate(
            { _id: lid },  
            { $set: { username, password } },
            { new: true }
        );

        if (!loginUpdate) {
            return res.status(404).json({ status: "error", message: `Login details not found for ID: ${lid}` });
        }

        res.json({ 
            status: "success", 
            message: "Profile updated successfully", 
            data: { userProfile, loginDetails: loginUpdate } 
        });

    } catch (e) {
        console.error("Error updating user profile:", e);
        res.status(500).json({ status: "error", message: "Internal server error" });
    }
});



app.post('/user_view_product', async (req, res) => {

    try {
        console.log("user_view_product", req.body)


        const reg = await product_table.find({})

        console.log("--------------", reg)

        res.json({ status: "success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})

// _________App__Product__Detail_view__________________________

app.post('/user_view_product_detail', async (req, res) => {

    try {
        console.log("user_view_product_detail", req.body)
        const { prid } = req.body
        console.log(prid)

        const reg = await product_table.find({ _id: prid })

        console.log("--------------", reg)

        res.json({ status: "ok", message: "success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})


//________App_machinery__cart_________________________

app.post('/user_add_product_cart', async (req, res) => {


    try {
        const { prid, quantity, uid } = req.body
        console.log("Add_Caruser_add_product_cartt", req.body)

        console.log("order..................now", prid)
        const qt = await product_table.findOne({ _id: prid })
        console.log(qt)

        if (parseInt(qt.quantity) >= parseInt(quantity)) {

            const final_quat = parseInt(qt.quantity - quantity)
            const quantityup = await product_table.findByIdAndUpdate({ _id: prid }, { $set: { quantity: final_quat } })
            quantityup.save()


            const ch1 = await Productorder.find({ USER_id: uid, status: "cart" })
            if (ch1.length > 0) {
                console.log("ch1" + ch1)
                const exist_amount = ch1[0].amount
                console.log("existing..................amount", exist_amount)

                const inv_price = parseInt(qt.price) * parseInt(quantity)

                const grand_total = parseInt(exist_amount) + (parseInt(qt.price) * parseInt(quantity))

                console.log("grand..................amount", grand_total)
                console.log("id..................amount", ch1[0]._id)

                const amountup = await Productorder.findByIdAndUpdate({ _id: ch1[0]._id }, { $set: { amount: grand_total } })
                amountup.save()

                const modt = Productorderdetails({
                    PRODUCT_ORDER_id: ch1[0]._id,
                    PRODUCT_id: prid,
                    quantity: quantity,
                    date: new Date().toISOString().split("T")[0],
                    total_amount: inv_price

                }).save()

            }
            else {

                const product = await product_table.findOne({ _id: prid })

                const am = product.price
                const total = am * quantity

                console.log(total + "------------------------------------")

                const ob = Productorder({
                    USER_id: uid,
                    date: new Date().toISOString().split("T")[0],
                    amount: total,
                    status: "cart",

                })
                ob.save()
                console.log(ob._id + "------------------------------------" + ob);

                const prod = Productorderdetails({
                    PRODUCT_ORDER_id: ob._id,
                    PRODUCT_id: prid,
                    quantity: quantity,
                    date: new Date().toISOString().split("T")[0],
                    total_amount: total


                }).save()
            }
            res.json({ status: "ok", message: "success" })
        } else {
            res.json({ status: true, message: "out of stock" })
        }
        console.log("end")




    }
    catch (errr) {
        console.log(errr)
        res.json({ status: false, message: "error" })
        console.log('error')

    }
})

app.post('/user_view_product_cart', async (req, res) => {

    try {
        console.log("user_view_product_cart", req.body)
        const { uid } = req.body


        const reg = await Productorder.findOne({ USER_id: uid, status: "cart" })

        console.log("--------------", reg)
        const data = await Productorderdetails.find({
            PRODUCT_ORDER_id: reg._id,
            // $ne stands for "not equal"
        }).populate("PRODUCT_id");
        var ls = []

        for (const item of data) {




            ls.push({ "_id": item._id, "prname": item.PRODUCT_id.name, "quantity": item.quantity, "date": item.date, "amount": item.total_amount, "image": item.PRODUCT_id.image })

        }
        console.log(ls)

        res.json({ status: "success", message: "Success", data: ls, "oid": reg._id })
    }
    catch (e) {
        console.log("======", e)

    }
})


app.post('/user_delete_product_cart', async (req, res) => {
    try {
        console.log("user_delete_product_cart", req.body)


        const { proid } = req.body

       
        const ob=await Productorderdetails.findOne({ _id: proid });
        const selqty=ob.quantity
        const selamt=ob.total_amount

        const prob=await product_table.findOne({_id:ob.PRODUCT_id})
        const prqty=prob.quantity

        const totalqty=parseInt(selqty)+parseInt(prqty)
        const finalqnty = await product_table.findByIdAndUpdate({ _id: ob.PRODUCT_id }, { $set: {quantity: totalqty } })
        finalqnty.save()

        console.log("Fq",finalqnty)

        const ord=await Productorder.findOne({_id:ob.PRODUCT_ORDER_id})

        const ordamount=ord.amount

        const divamount=parseInt(ordamount)-parseInt(selamt)

        const finalamount = await Productorder.findByIdAndUpdate({ _id:ob.PRODUCT_ORDER_id }, { $set: {amount: divamount } })
        finalamount.save()
        console.log("famount",finalamount)
        await Productorderdetails.findOneAndDelete({ _id: proid });

        res.json({ status: "ok", message: "Success" })
    }
    catch (e) {
        console.log("======", e)

    }
})


//________App_machinery__Order_________________________For Direct Order

app.post('/Add_product_order', async (req, res) => {


    try {
        const { prid, quantity, uid } = req.body
        console.log("Add_product_order", req.body)

        const qt = await product_table.findOne({ _id: prid })

        if (parseInt(qt.quantity) >= parseInt(quantity)) {
            const final_quat = parseInt(qt.quantity - quantity)
            const quantityup = await product_table.findByIdAndUpdate({ _id: prid }, { $set: { quantity: final_quat } })
            quantityup.save()

            const product = await product_table.findOne({ _id: prid }).populate('FARMER_id')

            const am = product.price
            const total = am * quantity

            console.log(total + "------------------------------------")

            const ob = Productorder({
                USER_id: uid,
                date: new Date().toISOString().split("T")[0],
                amount: total,
                status: "Uncompleted",



            })
            ob.save()
            console.log("ob====", ob)

            const prod = await Productorderdetails({
                PRODUCT_ORDER_id: ob._id,
                PRODUCT_id: prid,
                quantity: quantity,
                date: new Date().toISOString().split("T")[0],
                total_amount: total
            }).save();

            console.log("prod", prod);



            res.json({ status: "success", message: "success", oid: ob._id })
        }
        else {
            res.json({ status: "no", message: "no" })
        }
    }
    catch (errr) {
        console.log(errr)
        res.json({ status: false, message: "error" })
        console.log('error')

    }
})


//CART__PAYMENT
app.post('/User_cart_payment', async (req, res) => {
    try {
        console.log("User_product_cart_payment")
        const { oid, shipping_Address, amount, prid } = req.body;
        console.log(req.body)
        const da = await Productorder.findOneAndUpdate({ _id: oid }, { $set: { shipping_address: shipping_Address, payment_status: "Paid", status: "Paid" } });
        res.json({ status: "success", message: "success", data: da })
        console.log(da)

        const pt = await ProductPayment({
            amount: amount,
            status: "Paid",
            PRODUCT_ORDER_id: oid,
            date: new Date().toISOString().split("T")[0],
        })
        res.json({ status: "success", message: "success" })
    }
    catch (e) {
        console.log("Error", e)
    }
})

app.post('/User_product_order_payment', async (req, res) => {
    try {
        console.log("User_order_payment")
        const { oid, amount, shipping_Address, } = req.body;
        console.log(req.body)
        const da = await Productorder.findOneAndUpdate({ _id: oid }, { $set: { shipping_address: shipping_Address, payment_status: "Paid", status: "Paid" } });
        res.json({ status: "success", message: "success", data: da })

        const pt = await ProductPayment({
            amount: amount,
            status: "Paid",
            PRODUCT_ORDER_id: oid,
            date: new Date().toISOString().split("T")[0],
        })
        console.log(pt)
    }
    catch (e) {
        console.log("Error", e)
    }
})


app.post('/user_view_product_order', async (req, res) => {

    try {
        console.log("user_view_product_order", req.body)


        const reg = await Productorder.find({})

        console.log("--------------", reg)

        res.json({ status: "success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})

app.post('/user_view_product_order_details', async (req, res) => {


    try {
        console.log("user_view_product_order_detail", req.body)
        const { poid } = req.body


        const reg = await Productorderdetails.find({ PRODUCT_ORDER_id: poid }).populate("PRODUCT_id")

        console.log("--------------", reg)

        res.json({ status: "success", data: reg })
    }
    catch (e) {
        console.log("======", e)

    }
})
app.post('/user_view_farmer', async (req, res) => {
    try {
        const { prid } = req.body;
        console.log("user_view_farmer",prid);

        const reg = await product_table.findOne({ _id: prid }).populate('FARMER_id');

        if (!reg) {
            return res.status(404).json({ status: 'error', message: "Product  not found" });
        }

        console.log("Fetched Data with Farmer:", reg);

        res.json({ status: 'success', message: "Success", data: reg });
    } catch (e) {
        console.error("Error:", e);
        res.status(500).json({ status: 'error', message: "Internal Server Error" });
    }
});



app.listen(3000, '0.0.0.0', () => {
    console.log(`Conected with 3000`)
})
