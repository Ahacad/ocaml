(* TEST *)

(* A profile started from an allocation callback of a previous profile must use
   its own sampling rate from its first allocation on, whatever was left of the
   previous profile's sampling distance. See #15363. *)

module MP = Gc.Memprof

let blocks = 100
let sampled = ref 0
let restarted = ref false

let second =
  { MP.null_tracker with alloc_major = (fun _ -> incr sampled; None) }

let restart _ =
  if not !restarted then begin
    restarted := true;
    MP.stop ();
    ignore (MP.start ~sampling_rate:1. second)
  end;
  None

let () =
  (* On average, this profile samples one word in a million. *)
  ignore (MP.start ~sampling_rate:1e-6
            { MP.null_tracker with alloc_minor = restart });
  while not !restarted do
    ignore (Sys.opaque_identity (ref 0))
  done;
  for _ = 1 to blocks do
    (* larger than Max_young_wosize *)
    ignore (Sys.opaque_identity (Array.make 300 0))
  done;
  MP.stop ();
  assert (!sampled = blocks)
