import axios from 'axios';
import React from 'react'
import { useForm } from 'react-hook-form';
export const Add_machinery = () => {
    const { register, handleSubmit, formState: { errors }, } = useForm();


    const onSub = (data) => {
        try{
            axios({
              method: 'post',
              url: '/machinery_adding',
              data: data,
             
            })
              .then((response) => {
                  // console.log(response)
                
                const res = response.data;
                // console.log(res.status)
                alert(res.message)
                if(res.status)
                  {
                    var type=res.type
                    if(type == "admin")
                    {
                      window.location='/Admin_Home';
                    }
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
    }


  return (
    <div><form method="POST" onSubmit={handleSubmit(onSub)} enctype="multipart/form-data">
    <div>
        <label for="product_name">Product Name</label>
        <input type="text"  id="product_name" placeholder="name" name="name"  {...register("pname", { required: "Product name is required" })} />
                        {errors.pname && (<small className="text-danger">{errors.pname.message}</small>)}
    </div>
    <div>
        <label for="product_type"> Category</label>
        <input type="text"  id="product_type" placeholder="type" name="category" {...register("category", { required: "Category name is required" })} />
        {errors.category && (<small className="text-danger">{errors.category.message}</small>)}
    </div>
    <div class="form-group">
        <label for="price">price</label>
        <input type="number"  id="price" placeholder="price" name="price"{...register("price", { required: "Price name is required" })} />
        {errors.price && (<small className="text-danger">{errors.price.message}</small>)}
    </div>
    <div class="form-group">
        <label for="description">Description</label>
        <input type="text"  id="description" placeholder="Description" name="description"{...register("description", { required: "Description name is required" })} />
        {errors.description && (<small className="text-danger">{errors.description.message}</small>)}
    </div>
    <div class="form-group">
        <label for="quantity">Quantity</label>
        <input type="text"  id="quantity" placeholder="Quantity" name="quantity"{...register("quantity", { required: "Quantity is required" })} />
        {errors.quantity && (<small className="text-danger">{errors.quantity.message}</small>)}
    </div>
    <div class="mb-3">
        <label for="formFile" >Product Image</label>
        <input type="file"  {...register("image", { required: "Image  is required" })} />
        {errors.username && (<small className="text-danger">{errors.username.message}</small>)}<br></br>
    </div>
    <label>
          <div align="center">
            <input type="submit" name="Submit" value="Register" />
          </div>
          </label>
</form></div>
  )
}