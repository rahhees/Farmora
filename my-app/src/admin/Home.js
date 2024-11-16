import React from 'react'

export const Home = () => {

  return (
    <div className="">
      <h1>HOME</h1>
        <ul>
        <a href='/Admin_Manage_officer'>ADD&MANAGE OFFICER</a><br></br>
        <a href='/admin_View_farmer'>VERIFY FARMERS</a><br></br>
        <a href='/admin_View_complaints'>VIEW COMPLAINTS</a><br></br>
        <a href='/admin_view_user'>VIEW USERS</a><br></br>
        <a href='/admin_Send_reply'>SEND REPLY</a><br></br>
        
       
        <a><button>LOGOUT</button></a><br></br>
        </ul>
    </div>
  )
}

