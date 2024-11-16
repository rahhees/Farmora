import React,{useEffect,useState} from 'react';
import axios from 'axios';

export const Achievements = () => {

  const [result, getresult] = useState([])
  useEffect(() => {
    loaddata();
  }, []);
  function loaddata() {
    axios({
      method: 'post',
      url: '/view_achivements',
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

  return (
    <div><h1 align="center">ACHIEVEMENTS</h1>
      <table width="1104" border="1">
        <tr>
          <th width="146">NO</th>
          
          <th width="146">Farmer-Name</th>
          <th width="167">Achievement-Title</th>
          <th width="229">Description</th>
          <th width="281">Achievements-Date</th>
          <th width="247">Level</th>
        </tr>

        {result.map((s, index) => (
           <tr key={index}>
            <td>{index + 1}</td>
            <td>{s.FARMER_id.name}</td>
            {/* <td>{s.Achievement_id}</td> */}
            <td>{s.achievement_title}</td>
            <td>{s.description}</td>
            <td>{s.achievement_date}</td>      
            <td>{s.level}</td>
           
          </tr>)    
        )}
          </table>
          </div>
  )
}

