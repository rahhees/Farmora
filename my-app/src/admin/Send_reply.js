import React from 'react';
import { useForm } from 'react-hook-form';

export const Send_reply = () => {
        const { register, handleSubmit, formState: { errors }, } = useForm(); 
        const onSub=(data)=>{
    console.log(data);
        }
    return (
        <div>
            <h1 align="center">SEND REPLY</h1>
            <form id="form1" name="form1" method="post" action="" onSubmit={handleSubmit()}>
                <label >Reply</label>
                    <textarea name="reply"  {...register("reply", {required: "text is required"})}></textarea>
                    {errors.username && (<small className="text-danger">{errors.username.message}</small>)}
             
               
                        <input type="submit" name="Submit" value="Send" />
            </form>
            </div>
    )
}
