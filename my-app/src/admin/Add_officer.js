// import React from 'react';
// import { useForm } from 'react-hook-form';


// export const Add_officer = () => {
//     const { register, handleSubmit, formState: { errors }, } = useForm();
//     const onSub = (data) => {
//         console.log(data);
//     }
//     return (
//         <div>
//             <h1 align="center">ADD OFFICER</h1>
//             <form action="" method="post" enctype="multipart/form-data" name="form1" id="form1" onSubmit={handleSubmit(onSub)}>
//                 <label>Name :
//                     <input type="text" name='name' {...register("name", { required: "Name is required" })} />
//                     {errors.name && (<small className="text-danger">{errors.name.message}</small>)}
//                 </label>
//                 <p>Gender:
//                     <label>
//                         Male
//                         <input name="gender" type="radio" value="male" {...register("gender")} />
//                     </label>
//                     <label>
//                         Female
//                         <input name="gender" type="radio" value="female" {...register("gender")} />
//                     </label>
//                     {errors.gender && <small className="text-danger">{errors.gender.message}</small>}
//                 </p>

//                 <p>E-mail :
//                     <label>
//                         <input type="text" name="email" {...register("email", { required: "E-mail is required" })} />
//                         {errors.email && (<small className="text-danger">{errors.email.message}</small>)}
//                     </label>
//                 </p>
//                 <p>Phone :
//                     <label>
//                         <input type="text" name="phone"{...register("phone", { required: "Phone is required" })} />
//                         {errors.phone && (<small className="text-danger">{errors.phone.message}</small>)}
//                     </label>
//                 </p>
//                 <p>Place :
//                     <input type="text" name="place" {...register("place", { required: "Place is required" })} />
//                     {errors.place && (<small className="text-danger">{errors.place.message}</small>)}
//                 </p>
//                 <p>Image :
//                     <label>
//                         <input type="file" name="file"{...register("file", { required: "File is required" })} />
//                         {errors.file && (<small className="text-danger">{errors.file.message}</small>)}
//                     </label>
//                 </p>
//                 <button type="submit" class="btn btn-primary w-100">submit</button>
//             </form>
//         </div>
//     )
// }
