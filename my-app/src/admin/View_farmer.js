import React from 'react'

export const View_farmer = () => {

  return (
    <div><h1>Farmer Details</h1>
    <form id="form1" name="form1" method="post" action="">
      <table width="980" border="1">
        <tr>
          <td colspan="8"><label>
    
            <div align="left">
              <input type="text" name="textfield" />
              <input type="submit" name="Submit" value="search" />
            </div>
          </label></td>
        </tr>
        <tr>
          <td width="80">NAME</td>
          <td width="63">GENDER</td>
          <td width="79">PHOTO</td>
          <td width="101">E-MAIL</td>
          <td width="123">IMAGE</td>
          <td width="130">PLACE</td>
          <td width="135">PH-NO</td>
          <td width="217">Address</td>
        </tr>
        <tr>
          <td>&nbsp;</td>
          <td>&nbsp;</td>
          <td>&nbsp;</td>
          <td>&nbsp;</td>
          <td>&nbsp;</td>
          <td>&nbsp;</td>
          <td>&nbsp;</td>
          <td>&nbsp;</td>
        </tr>
      </table>
    </form></div>
  )
}
