
import './App.css';
import {Login_page} from './admin/Login_page';
import {Home} from './admin/Home';
import { Manage_officer } from './admin/Manage_officer';
// import { Add_officer } from './admin/Add_officer';
import { View_user } from './admin/View_user';
import { Send_reply } from './admin/Send_reply';
import { View_complaints } from './admin/View_complaints';
import {View_farmer} from './admin/View_farmer';

import { Home_page } from './Farmofficer/Home_page';
import {Feedback_rating} from './Farmofficer/Feedback_rating';
import {Doubts} from './Farmofficer/Doubts';
import { Register } from './Farmofficer/Register';
import {Subsidy_validation} from './Farmofficer/Subsidy_validation';
import {Order} from './Farmofficer/Order';
import {Achievements} from './Farmofficer/Achievements';
import {Allocation} from './Farmofficer/Allocation';
import {Booking} from './Farmofficer/Booking';
import {Scheme} from './Farmofficer/Scheme';
import {Order_details} from './Farmofficer/Order_details';
import { Add_plants } from './Farmofficer/Add_plants';
import { Add_machinery } from './Farmofficer/Add_machinery';
import { View_machinery } from './Farmofficer/View_machinery';
import { View_plants } from './Farmofficer/View_plants';
import { Send_notification } from './Farmofficer/Send_notification';
import 'bootstrap/dist/css/bootstrap.min.css';

import {
  BrowserRouter as Router,
  Switch,
  Route,
  Link,
  Routes,
} from "react-router-dom";



function App() {
  return (
    <>
<Router>
      <Routes>
        <Route exact path='' element={<Login_page></Login_page>}></Route>
        <Route exact path='/Admin_Home' element={<Home></Home>}></Route>
        {/* <Route exact path='/Admin_add_officer' element={<Add_officer></Add_officer>}></Route> */}
        <Route exact path='/Admin_Manage_officer' element={<Manage_officer></Manage_officer>}></Route>
        <Route exact path='/Admin_Send_reply' element={<Send_reply></Send_reply>}></Route>
        <Route exact path='/Admin_View_complaints' element={<View_complaints></View_complaints>}></Route>
        <Route exact path='/Admin_View_farmer' element={<View_farmer></View_farmer>}></Route>
        <Route exact path='/Admin_view_user' element={<View_user></View_user>}></Route>



     
        <Route exact path='/Farm_officer_Home' element={<Home_page></Home_page>}></Route>
        <Route exact path='/Farm_officer_Doubts' element={<Doubts></Doubts>}></Route>
        <Route exact path='/Farm_officer_Feedback_rating' element={<Feedback_rating></Feedback_rating>}></Route>
        <Route exact path='/Farm_officer_Order' element={<Order></Order>}></Route>
        <Route exact path='/Farm_officer_Subsidy_validation' element={<Subsidy_validation></Subsidy_validation>}></Route>
        <Route exact path='/Farm_officer_Register' element={<Register></Register>}></Route>
        <Route exact path='/Farm_officer_Achievements' element={<Achievements></Achievements>}></Route>
        <Route exact path='/Farm_officer_Booking' element={<Booking></Booking>}></Route>
        <Route exact path='/Farm_officer_Allocation' element={<Allocation></Allocation>}></Route>
        <Route exact path='/Farm_officer_Order_details' element={<Order_details></Order_details>}></Route>
        <Route exact path='/Farm_officer_Scheme' element={<Scheme></Scheme>}></Route>
        <Route exact path='/Farm_officer_Add_plants' element={<Add_plants></Add_plants>}></Route>
        <Route exact path='/Farm_officer_Add_machinery' element={<Add_machinery></Add_machinery>}></Route>
        <Route exact path='/Farm_officer_View_plants' element={<View_plants></View_plants>}></Route>
        <Route exact path='/Farm_officer_View_machinery' element={<View_machinery></View_machinery>}></Route>
        <Route exact path='/Farm_officer_Send_notification' element={<Send_notification></Send_notification>}></Route>





       
      </Routes>
    </Router>

   
    </>
  );
}

export default App;
