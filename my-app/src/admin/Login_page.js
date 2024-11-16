import React from 'react'
import { useForm } from 'react-hook-form';
import axios from 'axios'
export const Login_page = () => {

    const { register, handleSubmit, formState: { errors }, } = useForm();
    const onSub = (data) => {
        try{
            axios({
              method: 'post',
              url: '/login',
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
                    else{
                      var oid=res.oid //officer_id
                      var lid=res.lid //login_id
                      sessionStorage.setItem('uid', oid); //global_variable
                      sessionStorage.setItem('lid', lid);
                      window.location='/Farm_officer_Home';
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
        <div> 
            <div>
            <div className="login-container">
                <h2 className="text-center">Login</h2>
                <form onSubmit={handleSubmit(onSub)}>
                    <div className="mb-3">
                        <label for="username" class="form-label">Username</label>
                        <input type="text" class="form-control" id="username" placeholder="Enter your Username"  {...register("username", { required: "Username is required" })}
                        />
                        {errors.username && (<small className="text-danger">{errors.username.message}</small>)}
                    </div>
                    <div className="mb-3">
                        <label for="password" class="form-label">Password</label>
                        <input type="password" class="form-control" id="password" placeholder="Enter your password"  {...register("password", { required: "Password is required" })} />
                        {errors.password && (<small className="text-danger">{errors.password.message}</small>)}

                    </div>
                    <div className="mb-3 form-check">
                        <input type="checkbox" class="form-check-input" id="rememberMe" />
                        <label class="form-check-label" for="rememberMe">Remember me</label>
                    </div>
                    <input type='submit'></input>
                    {/* <button type="submit" class="btn btn-primary w-100">Login</button> */}
                </form>
                <div className="text-center mt-3">
                    <div> <a href="">Forgot password?</a></div>
                   
                    <div> <a href="/Farm_officer_Register">Register</a></div>
                </div>
            </div>
        </div>
        </div>
    )
}
