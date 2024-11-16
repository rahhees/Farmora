import React,{useEffect,useState} from 'react';
import axios from 'axios';

export const View_machinery = () => {
  const [result, getresult] = useState([])
  useEffect(() => {
    loaddata();
  }, []);
  function loaddata() {
    axios({
      method: 'post',
      url: '/view_machinery',
    })
      .then((response) => {
        const res = response.data;
        getresult(res.data || []);
        console.log(res);
      })
      .catch((error) => {
        if (error.response) {
          console.log(error.response);
          console.log(error.response.status);
          console.log(error.response.headers);
        }
      });}

  return (
    <div><h1 align="center">Machinery Details</h1>
    <table width="1137" border="1">
      <tr>
      <td width="158">No</td>
        <td width="158">Name</td>
        <td width="158">Category</td>
        <td width="158">Price</td>
        <td width="158">Description</td>
        <td width="158">Stock-Quantity</td>
        <td width="143">Image</td>
      </tr>
      {result.map((s, index) => (
           <tr key={index}>
            <td>{index + 1}</td>
            <td>{s.name}</td>
            <td>{s.category}</td>
            <td>{s.price}</td>
            <td>{s.description}</td>      
            <td>{s.quantity}</td>
            <td><img src={s.image} height="100px" width="100px"></img></td>
          </tr>)    
        )}
    </table></div>
  )
}

