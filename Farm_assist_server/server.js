const express=require('express')
const { MongoClient } = require('mongodb');
const db= require('./config/db')
const multer = require('multer'); //for image upload
const path=require('path')
const fs = require('fs');
app=express()
app.use(express.json());

// If you are expecting URL-encoded data (e.g., from HTML forms), add:
app.use(express.urlencoded({ extended: true }));

const storage = multer.diskStorage({
    destination: function (req,file,cb){
        cb(null,'uploads/');
    },
    filename: function (req, file,cb){
        cb(null, Date.now() + '-' + path.extname(file.originalname));
    }
});

const upload = multer({ storage: storage });
app.use(express.static('uploads'))
app.use(express.static(path.join(__dirname,'uploads')))
app.use('/uploads',express.static('uploads'))




const login_table=require('./models/Login')
const officer_table=require('./models/Officer')
const achievement_table=require('./models/Achievement')
const machinery_table=require('./models/Machinery')
const farmer_table=require('./models/Farmer')


app.post('/officerregistration',upload.single('image'),async (req,res) =>{
    try{ 
        console.log("%%%%%%%%%%%%%%%%%%",req.body)
        var fn=`http://localhost:3000/uploads/${req.file.filename}`

    const{name,position,email,phone,gender,place,pin,post,username,password }=req.body
    const log=login_table({
        username:username,
        password:password,
        type:"pending"
    });
    log.save();

    const reg=officer_table({
        name:name,
        position:position,
        email:email,
        phone:phone,
        gender:gender,
        place:place,
        pin:pin,
        post:post,
        image:fn,
        LOGIN_id:log._id

    }).save()


    res.json({status: true,message:"Success"})
}
catch (e){
    console.log("======",e)

}
})




app.post('/machinery_adding',upload.single('image'),async (req,res) =>{
    try{ 
        console.log("%%%%%%%%%%%%%%%%%%",req.body)
        var fn=`http://localhost:3000/uploads/${req.file.filename}`

    const{pname,category,price,description,quantity}=req.body
  

    const ma=machinery_table({
        name:pname,
        category:category,
        price:price,
        description,description,
        quantity:quantity,
        image:fn

    }).save()


    res.json({status: true,message:"Success"})
}
catch (e){
    console.log("======",e)

}
})


app.post("/login",async (req,res)=>{
    try{
        console.log(req.body)
        const{username,password}=req.body
        const ob=await login_table.find({username:username,password:password})
        console.log(ob)
        if(ob.length>0)
        {
            if(ob[0].type=="admin")
            {
                res.json({status: true,message:"Success",type:"admin"})
            }
            else if(ob[0].type=="officer"){
             
                const off=await officer_table.find({LOGIN_id:ob[0]._id} )
                console.log(off)
                if (off.length>0){ 
                    res.json({status: true,message:"Success",lid:ob[0]._id,oid:off[0]._id,type:"officer"} //officer_id,login_id
                    )}
                else{
                res.json({status: false,message:"no"})
                }
            }else{ 
                res.json({status: false,message:"no"})
            }
            
           
        }else{ 
            console.log("xxx=====")
            res.json({status: false,message:"no"})

        }
        
    }
    catch(e){
        console.log("---")
        console.log(e)
    }
})


app.post('/view_officer',async (req,res) =>{
    try{
        console.log("%%%%%%%%%%%%%%%%%% view con",req.body)
   
 
   
    const reg=await officer_table.find({}).populate("LOGIN_id") //starts with
 
    console.log("--------------",reg)

    res.json({status: true,message:"Success",data:reg})
}
catch (e){
    console.log("======",e)

}
})

app.post('/view_achivements',async (req,res) =>{
    try{
        console.log("%%%%%%%%%%%%%%%%%% view con",req.body)
   
 
   
    const reg=await achievement_table.find({}).populate("FARMER_id").populate("OFFICER_id")//starts with
 
    console.log("--------------",reg)

    res.json({status: true,message:"Success",data:reg})
}
catch (e){
    console.log("======",e)

}
})
app.post('/view_machinery',async (req,res) =>{
    try{
        console.log("%%%%%%%%%%%%%%%%%% view con",req.body)
   
 
   
    const reg=await machinery_table.find({}).populate("SUBSIDY_id").populate("OFFICER_id").populate("PAYMENT_id")//starts with
 
    console.log("--------------",reg)

    res.json({status: true,message:"Success",data:reg})
}
catch (e){
    console.log("======",e)

}
})


app.post('/Admin_Accept_officer',async(req,res)=>{

    const {off_lid}=req.body;
    const reg=await login_table.findByIdAndUpdate({_id:off_lid},{$set:{type:"officer"}})
    reg.save()
    res.json({status: true,message:"Success"})
   
})
app.post('/Admin_Reject_officer',async(req,res)=>{

    const {off_lid}=req.body;
    const reg=await login_table.findByIdAndUpdate({_id:off_lid},{$set:{type:"Rejected"}})
    reg.save()
    res.json({status:true,message:"Rejected"})

})


app.listen(3000,()=>{
    console.log(`Conected with 3000`)
})
