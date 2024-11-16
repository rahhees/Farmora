import React from 'react'

export const Add_plants = () => {

  return (
    <div><form method="POST" action="/admin/add-product" enctype="multipart/form-data">
    <div>
        <label for="product_name">Product Name</label>
        <input type="text"  id="product_name" placeholder="name" name="name"/>
    </div>
    <div>
        <label for="product_type"> Product Type</label>
        <input type="text" class="form-control" id="product_type" placeholder="type" name="type"/>
    </div>
    <div class="form-group">
        <label for="description">Description</label>
        <input type="text"  id="description" placeholder="Description" name="description"/>
    </div>
    <div class="form-group">
        <label for="price">price</label>
        <input type="number"  id="price" placeholder="price" name="price"/>
    </div>
    <div class="mb-3">
        <label for="formFile" >image</label>
        <input  type="file" id="formFile" name="img"/>
    </div>
    <button type="submit" class="btn btn-primary">Submit</button>
</form></div>
  )
}