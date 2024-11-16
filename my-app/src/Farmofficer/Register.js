import React from 'react';
import { useForm } from 'react-hook-form';
import axios from 'axios'

export const Register = () => {
  const { register, handleSubmit, formState: { errors }, } = useForm();
  const onSub = (data) => {

    alert("clicked........."+data)
    alert(data.image[0])
    data.image=data.image[0]

    alert("clicked........."+data.image)
// ============================
try{
    axios({
      method: 'post',
      url: '/officerregistration',
      data: data,
      headers: {
        'Content-Type': 'multipart/form-data'
      }
    })
      .then((response) => {
          // console.log(response)
        
        const res = response.data;
        // console.log(res.status)
        alert(res.message)
        if(res.status)
          {
              console.log("qwertyu")
  window.location='/';
          }
       
        console.log(res);
      })
      .catch((error) => {
        if (error.response) {
          console.log(error.response);
          console.log(error.response.status);
          console.log(error.response.headers);
        }
      });
    }
    catch(e){
      alert(e)
    }

// ========================================================================

  }

  return (
    <div>
      <h1 align="center">REGISTER</h1>
      <form onSubmit={handleSubmit(onSub)}  encType="multipart/form-data"> 
        <label>Name : </label>
        <input type="text" name="name"  {...register("name", { required: "Name is required" })} />
        {errors.name && (<small className="text-danger">{errors.name.message}</small>)}<br></br>
        <label>Gender :</label>
        <label>
          Male
          <input name="gender" type="radio" value="male" {...register("gender")} />
        </label>
        <label>
          Female
          <input name="gender" type="radio" value="female" {...register("gender")} />
        </label>
        {errors.gender && <small className="text-danger">{errors.gender.message}</small>}<br></br>
        <p align="left">Position :
          <select name="select" {...register("position")}>
            <option value="Farm Manager">Farm Manager</option>
            <option value="Field Supervisor">Field Supervisor</option>
            <option value="Agriculture Technician">Agriculture Technician</option>
            <option value="Live Stock Supervisor">Live Stock Supervisor</option>
            <option value="Irrigation Supervisor">Irrigation Supervisor</option>
            <option value="Pest and Disease Control Officer ">Pest and Disease Control Officer</option>
            <option value="Farm Mechanic">Farm Mechanic</option>
            <option value="Supply Chain Officer">Supply Chain Officer</option>
            <option value="Post and Harvest Supervisor">Post and Harvest Supervisor</option>
            <option value="Environmental and Safety Officer">Environmental and Safety Officer</option>
          </select>
        </p><br></br>
        <label>Location :</label>
    
        <input type="text" name='place'{...register("place", { required: "Location is required" })} />
        {errors.location && (<small className="text-danger">{errors.username.message}</small>)}<br></br>
        <label>pin</label>
        <input type="text" name='pin'{...register("pin", { required: "Location is required" })} />
        {errors.location && (<small className="text-danger">{errors.username.message}</small>)}<br></br>


        <label>post</label>
        <input type="text" name='post'{...register("post", { required: "Location is required" })} />
        {errors.location && (<small className="text-danger">{errors.username.message}</small>)}<br></br>
        <label>Mobile Number:</label>
        <input type="number" name="phone" {...register("phone", { required: "Mobile number is required" })} />
        {errors.username && (<small className="text-danger">{errors.username.message}</small>)}<br></br>
        <label>E-mail:</label>
        <input type="text" name="email" {...register("email", { required: "E-mail  is required" })} />
        {errors.username && (<small className="text-danger">{errors.username.message}</small>)}<br></br>
        <label>Image :</label>
        <input type="file"  {...register("image", { required: "Image  is required" })} />
        {errors.username && (<small className="text-danger">{errors.username.message}</small>)}<br></br>
        <label>Username : </label>
        <input type="text" name="name"  {...register("username", { required: "Name is required" })} />
        {errors.name && (<small className="text-danger">{errors.name.message}</small>)}<br></br>
        <label>password : </label>
        <input type="password" name="password"  {...register("password", { required: "Name is required" })} />
        {errors.name && (<small className="text-danger">{errors.name.message}</small>)}<br></br>
        <label>
          <div align="center">
            <input type="submit" name="Submit" value="Register" />
          </div>
          </label>
      </form>
    </div>
  )
}

