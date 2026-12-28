(* TEST
 include dynlink;
 readonly_files = "nested_public.ml outer_private.ml dependent_public.ml";
 libraries = "";
 shared-libraries;
 setup-ocamlc.byte-build-env;

 module = "nested_public.ml";
 ocamlc.byte;
 module = "outer_private.ml";
 ocamlc.byte;
 module = "dependent_public.ml";
 ocamlc.byte;
 module = "same_name.ml";
 ocamlc.byte;

 unset module;
 flags = "-a";
 program = "outer_lib.cma";
 all_modules = "nested_public.cmo outer_private.cmo";
 ocamlc.byte;
 unset flags;
 program = "${test_build_directory}/same_name.byte";
 libraries = "dynlink";
 all_modules = "same_name.cmo";
 ocamlc.byte;
 run;
*)

(* The library that is loaded privately has its own copy of the unit that its
   initializer loads publicly. Only the private copy must be hidden. *)

let () =
  Dynlink.loadfile_private "outer_lib.cma";
  Dynlink.loadfile "dependent_public.cmo"
