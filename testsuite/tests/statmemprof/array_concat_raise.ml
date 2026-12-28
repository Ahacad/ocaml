(* TEST *)

(* Array.concat keeps temporary storage outside the OCaml heap when it is
   given more than 16 arrays. Check that an exception raised by an allocation
   callback goes through it cleanly. The storage itself is only visible to
   leak checkers. See #15356. *)

module MP = Gc.Memprof

exception Raised

let concat l = Sys.opaque_identity (Array.concat l)

let test n =
  (* 32 * 16 > Max_young_wosize: the result goes to the major heap *)
  let l = List.init n (fun i -> Array.make 32 i) in
  let tracker =
    { MP.null_tracker with alloc_major = (fun _ -> raise Raised) } in
  ignore (MP.start ~sampling_rate:1. tracker);
  let raised =
    match concat l with
    | _ -> false
    | exception Raised -> true
  in
  MP.stop ();
  assert raised;
  let a = concat l in
  assert (Array.length a = 32 * n);
  Array.iteri (fun i x -> assert (x = i / 32)) a

let () = List.iter test [16; 17; 100]
