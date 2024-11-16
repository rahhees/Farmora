import React, { useEffect, useState } from 'react'
import axios from 'axios';
import { useForm } from 'react-hook-form';

export const Manage_officer = () => {

  const { register, handleSubmit, formState: { errors }, } = useForm();
  const [result, getresult] = useState([])
  useEffect(() => {
    loaddata();
  }, []);
  function loaddata() {
    axios({
      method: 'post',
      url: '/view_officer',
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
      });

  }
  function acceptofficer(lid) {
   
    axios({
      method: 'post',
      url: '/Admin_Accept_officer',
      data:{"off_lid":lid}
    })
      .then((response) => {
        const res = response.data;
        alert(res.status)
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
  function rejectofficer(lid) {
    axios({
      method: 'post',
      url: '/Admin_Reject_officer',
      data:{"off_lid":lid}
    })
      .then((response) => {
        const res = response.data;
        alert(res.status)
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

  return (
    <div>
      <h1>MANAGE OFFICER</h1>
      <form id="form1" name="form1" method="post" action="">
        <table border="1">
          <tr>
            <td colspan="8"><label>

              <div align="left">
                <input type="text" name="textfield" />
                <input type="submit" name="Submit" value="search" />
              </div>
            </label></td>
          </tr>
          <tr>
  <th style={{ width: '5%' }}>NO</th>
  <th style={{ width: '15%' }}>NAME</th>
  <th style={{ width: '10%' }}>POSITION</th>
  <th style={{ width: '5%' }}>GENDER</th>
  <th style={{ width: '10%' }}>PLACE</th>
  <th style={{ width: '10%' }}>POST</th>
  <th style={{ width: '5%' }}>PIN</th>
 <th style={{ width: '15%' }}>E-MAIL</th>
  <th style={{ width: '10%' }}>PH-NO</th>
  <th style={{ width: '10%' }}>IMAGE</th>
  <th style={{ width: '5%' }}>EDIT/APPROVE</th>
</tr>

          {result.map((s,index) => (

            <tr  key={index}>
               <td>{index + 1}</td>
              <td>{s.name}</td>
              <td>{s.position}</td>
              <td>{s.gender}</td>
              <td>{s.place}</td>
              <td>{s.post}</td>
              <td>{s.pin}</td>
              <td>{s.email}</td>
              <td>{s.phone}</td>
              <td><img src={s.image} height="100px" width="100px"></img></td>
              
                    <td>
                      {s.LOGIN_id.type == 'pending'?(
                        <div>
                      <a href='#' onClick={()=>acceptofficer(s.LOGIN_id._id)}>Accept</a>
                      <a href='#' onClick={()=>rejectofficer(s.LOGIN_id._id)}>Reject</a>
                      </div>
                      ):(s.LOGIN_id.type)}
                    </td> 
            </tr>
          )

          )}


        </table>
      </form>
    </div>
  )
}
