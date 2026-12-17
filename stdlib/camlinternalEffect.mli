(**************************************************************************)
(*                                                                        *)
(*                                 OCaml                                  *)
(*                                                                        *)
(*   All rights reserved.  This file is distributed under the terms of    *)
(*   the GNU Lesser General Public License version 2.1, with the          *)
(*   special exception on linking described in the file LICENSE.          *)
(*                                                                        *)
(**************************************************************************)

@@ portable

open! Stdlib

(** Run-time support for effect-handler syntax.
    All functions in this module are for system use only, not for the
    casual user. *)

val alloc_cont : 'a -> Obj.t Atomic.t

val unwrap_handled_effect_envelope : 'a eff -> #(bool * Obj.t * Obj.t)
(** Unwrap an internal envelope created when a handled effect crosses a
    non-handled stack, C callback barrier, or non-native runtime. Returns
    [#(true, handler, op)] when [e] is an envelope and [#(false, _, _)]
    otherwise. *)
