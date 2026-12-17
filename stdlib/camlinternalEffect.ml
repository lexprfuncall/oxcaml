(**************************************************************************)
(*                                                                        *)
(*                                 OCaml                                  *)
(*                                                                        *)
(*   All rights reserved.  This file is distributed under the terms of    *)
(*   the GNU Lesser General Public License version 2.1, with the          *)
(*   special exception on linking described in the file LICENSE.          *)
(*                                                                        *)
(**************************************************************************)

open! Stdlib

(* Wrap a raw runtime continuation in the atomic shim expected by
   [Stdlib.Effect]. *)
let[@inline] alloc_cont k = Atomic.make (Obj.repr k)

(* Internal envelope used when a handled effect crosses a non-handled stack,
   C callback barrier, or non-native runtime. Kept private to this module so
   safe [Stdlib.Effect] handlers cannot forge envelopes or resume them at an
   arbitrary type. *)
type _ eff += Handled_effect_envelope : Obj.t * Obj.t -> Obj.t eff

external register_named_value : string -> 'a -> unit
  = "caml_register_named_value"

let () =
  register_named_value "Effect.Handled_effect_envelope"
    (Obj.field
       (Obj.repr (Handled_effect_envelope (Obj.repr (), Obj.repr ())))
       0)

let[@inline] unwrap_handled_effect_envelope (type a) (e : a eff)
  : #(bool * Obj.t * Obj.t) =
  match (Obj.magic e : Obj.t eff) with
  | Handled_effect_envelope (h, op) -> #(true, h, op)
  | _ -> #(false, Obj.repr (), Obj.repr ())
