(* TEST
 include dynlink;
 readonly_files = "nested_public.ml outer_private.ml dependent_public.ml";
 libraries = "";
 shared-libraries;
 {
   setup-ocamlc.byte-build-env;

   module = "nested_public.ml";
   ocamlc.byte;
   module = "outer_private.ml";
   ocamlc.byte;
   module = "dependent_public.ml";
   ocamlc.byte;
   module = "main.ml";
   ocamlc.byte;

   unset module;
   program = "${test_build_directory}/main.byte";
   libraries = "dynlink";
   all_modules = "main.cmo";
   ocamlc.byte;
   run;
 }{
   native-dynlink;
   setup-ocamlopt.byte-build-env;

   module = "nested_public.ml";
   ocamlopt.byte;
   module = "outer_private.ml";
   ocamlopt.byte;
   module = "dependent_public.ml";
   ocamlopt.byte;
   module = "main.ml";
   ocamlopt.byte;

   unset module;
   flags = "-shared";
   program = "nested_public.cmxs";
   all_modules = "nested_public.cmx";
   ocamlopt.byte;
   program = "outer_private.cmxs";
   all_modules = "outer_private.cmx";
   ocamlopt.byte;
   program = "dependent_public.cmxs";
   all_modules = "dependent_public.cmx";
   ocamlopt.byte;
   unset flags;
   program = "${test_build_directory}/main.exe";
   libraries = "dynlink";
   all_modules = "main.cmx";
   ocamlopt.byte;
   run;
 }
*)

(* A plugin that is loaded privately can load another plugin publicly. The
   second one must stay visible to plugins loaded later. See #15239. *)

let () =
  let file f = Dynlink.adapt_filename f in
  Dynlink.loadfile_private (file "outer_private.cmo");
  Dynlink.loadfile (file "dependent_public.cmo")
