import React from 'react'

export const View_complaints = () => {
    return (
        <div>
            <h1 align="center">VIEW COMPLAINTS</h1>
            <p align="center">&nbsp;</p>
            <form id="form3" name="form3" method="post" action="">
                <label></label>
                Date :
                <input type="text" name="textfield3" />
                <input type="submit" name="Search" value="Submit" />
            </form>


            <table width="1073" border="1">
                <tr>
                    <td width="222">Farmer Name </td>
                    <td width="287">Complaint Description </td>
                    <td width="297">Date</td>
                    <td width="239">Reply</td>
                </tr>
                <tr>
                    <td>&nbsp;</td>
                    <td>&nbsp;</td>
                    <td>&nbsp;</td>
                    <td>&nbsp;</td>
                </tr>
                <tr>
                    <td>&nbsp;</td>
                    <td>&nbsp;</td>
                    <td>&nbsp;</td>
                    <td>&nbsp;</td>
                </tr>
            </table>
        </div>
    )
}
