(module
 (type $0 (func))
 (type $1 (func (param i32)))
 (type $2 (func (param i32 i32) (result i32)))
 (type $3 (func (result i32)))
 (type $4 (func (param i32) (result i32)))
 (type $5 (func (param i32 i32)))
 (type $6 (func (param i32 i32 i32 i32)))
 (type $7 (func (param i32 i32 i32)))
 (type $8 (func (param i32 i32 i64)))
 (import "env" "abort" (func $~lib/builtins/abort (param i32 i32 i32 i32)))
 (global $exceptions/semantics/log (mut i32) (i32.const 1056))
 (global $exceptions/semantics/handlers (mut i32) (i32.const 1120))
 (global $~lib/rt/itcms/total (mut i32) (i32.const 0))
 (global $~lib/rt/itcms/threshold (mut i32) (i32.const 0))
 (global $~lib/rt/itcms/state (mut i32) (i32.const 0))
 (global $~lib/rt/itcms/visitCount (mut i32) (i32.const 0))
 (global $~lib/rt/itcms/pinSpace (mut i32) (i32.const 0))
 (global $~lib/rt/itcms/iter (mut i32) (i32.const 0))
 (global $~lib/rt/itcms/toSpace (mut i32) (i32.const 0))
 (global $~lib/rt/itcms/white (mut i32) (i32.const 0))
 (global $~lib/rt/itcms/fromSpace (mut i32) (i32.const 0))
 (global $~lib/rt/tlsf/ROOT (mut i32) (i32.const 0))
 (global $~lib/__closure_env (mut i32) (i32.const 0))
 (global $~lib/memory/__stack_pointer (mut i32) (i32.const 37848))
 (memory $0 1)
 (data $0 (i32.const 1036) "\1c")
 (data $0.1 (i32.const 1048) "\02")
 (data $1 (i32.const 1068) "\1c")
 (data $1.1 (i32.const 1080) "\01")
 (data $2 (i32.const 1100) ",")
 (data $2.1 (i32.const 1112) "\04\00\00\00\10\00\00\00@\04\00\00@\04")
 (data $3 (i32.const 1148) "\1c")
 (data $3.1 (i32.const 1160) "\02\00\00\00\02\00\00\00x")
 (data $4 (i32.const 1180) "<")
 (data $4.1 (i32.const 1192) "\02\00\00\00(\00\00\00A\00l\00l\00o\00c\00a\00t\00i\00o\00n\00 \00t\00o\00o\00 \00l\00a\00r\00g\00e")
 (data $6 (i32.const 1276) "<")
 (data $6.1 (i32.const 1288) "\02\00\00\00 \00\00\00~\00l\00i\00b\00/\00r\00t\00/\00i\00t\00c\00m\00s\00.\00t\00s")
 (data $8 (i32.const 1372) "<")
 (data $8.1 (i32.const 1384) "\02\00\00\00$\00\00\00I\00n\00d\00e\00x\00 \00o\00u\00t\00 \00o\00f\00 \00r\00a\00n\00g\00e")
 (data $10 (i32.const 1468) "<")
 (data $10.1 (i32.const 1480) "\02\00\00\00\1e\00\00\00~\00l\00i\00b\00/\00r\00t\00/\00t\00l\00s\00f\00.\00t\00s")
 (data $11 (i32.const 1532) "\1c")
 (data $11.1 (i32.const 1544) "\02\00\00\00\n\00\00\00E\00r\00r\00o\00r")
 (data $12 (i32.const 1564) ",")
 (data $12.1 (i32.const 1576) "\02\00\00\00\14\00\00\00R\00a\00n\00g\00e\00E\00r\00r\00o\00r")
 (data $13 (i32.const 1612) "|")
 (data $13.1 (i32.const 1624) "\02\00\00\00d\00\00\00t\00o\00S\00t\00r\00i\00n\00g\00(\00)\00 \00r\00a\00d\00i\00x\00 \00a\00r\00g\00u\00m\00e\00n\00t\00 \00m\00u\00s\00t\00 \00b\00e\00 \00b\00e\00t\00w\00e\00e\00n\00 \002\00 \00a\00n\00d\00 \003\006")
 (data $14 (i32.const 1740) "\1c")
 (data $14.1 (i32.const 1752) "\02\00\00\00\02\00\00\000")
 (data $15 (i32.const 1772) "0\000\000\001\000\002\000\003\000\004\000\005\000\006\000\007\000\008\000\009\001\000\001\001\001\002\001\003\001\004\001\005\001\006\001\007\001\008\001\009\002\000\002\001\002\002\002\003\002\004\002\005\002\006\002\007\002\008\002\009\003\000\003\001\003\002\003\003\003\004\003\005\003\006\003\007\003\008\003\009\004\000\004\001\004\002\004\003\004\004\004\005\004\006\004\007\004\008\004\009\005\000\005\001\005\002\005\003\005\004\005\005\005\006\005\007\005\008\005\009\006\000\006\001\006\002\006\003\006\004\006\005\006\006\006\007\006\008\006\009\007\000\007\001\007\002\007\003\007\004\007\005\007\006\007\007\007\008\007\009\008\000\008\001\008\002\008\003\008\004\008\005\008\006\008\007\008\008\008\009\009\000\009\001\009\002\009\003\009\004\009\005\009\006\009\007\009\008\009\009")
 (data $16 (i32.const 2172) "\1c\04")
 (data $16.1 (i32.const 2184) "\02\00\00\00\00\04\00\000\000\000\001\000\002\000\003\000\004\000\005\000\006\000\007\000\008\000\009\000\00a\000\00b\000\00c\000\00d\000\00e\000\00f\001\000\001\001\001\002\001\003\001\004\001\005\001\006\001\007\001\008\001\009\001\00a\001\00b\001\00c\001\00d\001\00e\001\00f\002\000\002\001\002\002\002\003\002\004\002\005\002\006\002\007\002\008\002\009\002\00a\002\00b\002\00c\002\00d\002\00e\002\00f\003\000\003\001\003\002\003\003\003\004\003\005\003\006\003\007\003\008\003\009\003\00a\003\00b\003\00c\003\00d\003\00e\003\00f\004\000\004\001\004\002\004\003\004\004\004\005\004\006\004\007\004\008\004\009\004\00a\004\00b\004\00c\004\00d\004\00e\004\00f\005\000\005\001\005\002\005\003\005\004\005\005\005\006\005\007\005\008\005\009\005\00a\005\00b\005\00c\005\00d\005\00e\005\00f\006\000\006\001\006\002\006\003\006\004\006\005\006\006\006\007\006\008\006\009\006\00a\006\00b\006\00c\006\00d\006\00e\006\00f\007\000\007\001\007\002\007\003\007\004\007\005\007\006\007\007\007\008\007\009\007\00a\007\00b\007\00c\007\00d\007\00e\007\00f\008\000\008\001\008\002\008\003\008\004\008\005\008\006\008\007\008\008\008\009\008\00a\008\00b\008\00c\008\00d\008\00e\008\00f\009\000\009\001\009\002\009\003\009\004\009\005\009\006\009\007\009\008\009\009\009\00a\009\00b\009\00c\009\00d\009\00e\009\00f\00a\000\00a\001\00a\002\00a\003\00a\004\00a\005\00a\006\00a\007\00a\008\00a\009\00a\00a\00a\00b\00a\00c\00a\00d\00a\00e\00a\00f\00b\000\00b\001\00b\002\00b\003\00b\004\00b\005\00b\006\00b\007\00b\008\00b\009\00b\00a\00b\00b\00b\00c\00b\00d\00b\00e\00b\00f\00c\000\00c\001\00c\002\00c\003\00c\004\00c\005\00c\006\00c\007\00c\008\00c\009\00c\00a\00c\00b\00c\00c\00c\00d\00c\00e\00c\00f\00d\000\00d\001\00d\002\00d\003\00d\004\00d\005\00d\006\00d\007\00d\008\00d\009\00d\00a\00d\00b\00d\00c\00d\00d\00d\00e\00d\00f\00e\000\00e\001\00e\002\00e\003\00e\004\00e\005\00e\006\00e\007\00e\008\00e\009\00e\00a\00e\00b\00e\00c\00e\00d\00e\00e\00e\00f\00f\000\00f\001\00f\002\00f\003\00f\004\00f\005\00f\006\00f\007\00f\008\00f\009\00f\00a\00f\00b\00f\00c\00f\00d\00f\00e\00f\00f")
 (data $17 (i32.const 3228) "\\")
 (data $17.1 (i32.const 3240) "\02\00\00\00H\00\00\000\001\002\003\004\005\006\007\008\009\00a\00b\00c\00d\00e\00f\00g\00h\00i\00j\00k\00l\00m\00n\00o\00p\00q\00r\00s\00t\00u\00v\00w\00x\00y\00z")
 (data $18 (i32.const 3324) "\1c")
 (data $18.1 (i32.const 3336) "\02\00\00\00\04\00\00\00n\00o")
 (data $19 (i32.const 3356) "\1c")
 (data $19.1 (i32.const 3368) "\02\00\00\00\04\00\00\00x\001")
 (data $20 (i32.const 3388) "L")
 (data $20.1 (i32.const 3400) "\02\00\00\00.\00\00\00e\00x\00c\00e\00p\00t\00i\00o\00n\00s\00/\00s\00e\00m\00a\00n\00t\00i\00c\00s\00.\00t\00s")
 (data $21 (i32.const 3468) "\1c")
 (data $21.1 (i32.const 3480) "\02\00\00\00\04\00\00\00m\00y")
 (data $22 (i32.const 3500) "<")
 (data $22.1 (i32.const 3512) "\02\00\00\00 \00\00\00i\00n\00v\00a\00l\00i\00d\00 \00d\00o\00w\00n\00c\00a\00s\00t")
 (data $23 (i32.const 3564) "\1c")
 (data $23.1 (i32.const 3576) "\02\00\00\00\02\00\00\00t")
 (data $24 (i32.const 3596) "\1c")
 (data $24.1 (i32.const 3608) "\02\00\00\00\02\00\00\00f")
 (data $25 (i32.const 3628) "\1c")
 (data $25.1 (i32.const 3640) "\02\00\00\00\04\00\00\00t\00f")
 (data $26 (i32.const 3660) "\1c")
 (data $26.1 (i32.const 3672) "\02\00\00\00\02\00\00\00a")
 (data $27 (i32.const 3692) "\1c")
 (data $27.1 (i32.const 3704) "\02\00\00\00\04\00\00\00c\00:")
 (data $28 (i32.const 3724) "\1c")
 (data $28.1 (i32.const 3736) "\02\00\00\00\02\00\00\00F")
 (data $29 (i32.const 3756) ",")
 (data $29.1 (i32.const 3768) "\02\00\00\00\10\00\00\00z\00z\00z\00z\00z\00z\00z\00z")
 (data $30 (i32.const 3804) "\1c")
 (data $30.1 (i32.const 3816) "\02\00\00\00\06\00\00\00c\00:\00a")
 (data $31 (i32.const 3836) "\1c")
 (data $31.1 (i32.const 3848) "\02\00\00\00\02\00\00\00i")
 (data $32 (i32.const 3868) "\1c")
 (data $32.1 (i32.const 3880) "\02\00\00\00\08\00\00\00d\00e\00e\00p")
 (data $33 (i32.const 3900) "\1c")
 (data $33.1 (i32.const 3912) "\02\00\00\00\02\00\00\00X")
 (data $34 (i32.const 3932) "\1c")
 (data $34.1 (i32.const 3944) "\02\00\00\00\04\00\00\00i\00f")
 (data $35 (i32.const 3964) "\1c")
 (data $35.1 (i32.const 3976) "\02\00\00\00\08\00\00\000\001\002\003")
 (data $36 (i32.const 3996) "\1c")
 (data $36.1 (i32.const 4008) "\02\00\00\00\02\00\00\00j")
 (data $37 (i32.const 4028) "\1c")
 (data $37.1 (i32.const 4040) "\02\00\00\00\06\00\00\00j\00a\00f")
 (data $38 (i32.const 4060) "\1c")
 (data $38.1 (i32.const 4072) "\02\00\00\00\02\00\00\001")
 (data $39 (i32.const 4092) "\1c")
 (data $39.1 (i32.const 4104) "\02\00\00\00\02\00\00\002")
 (data $40 (i32.const 4124) "\1c")
 (data $40.1 (i32.const 4136) "\02\00\00\00\04\00\00\001\002")
 (data $41 (i32.const 4156) "\1c")
 (data $41.1 (i32.const 4168) "\02\00\00\00\02\00\00\00b")
 (data $42 (i32.const 4188) "\1c")
 (data $42.1 (i32.const 4200) "\02\00\00\00\04\00\00\00a\00b")
 (data $43 (i32.const 4220) "\1c")
 (data $43.1 (i32.const 4232) "\02\00\00\00\06\00\00\00o\00n\00e")
 (data $44 (i32.const 4252) "\1c")
 (data $44.1 (i32.const 4264) "\02\00\00\00\08\00\00\00+\00t\00w\00o")
 (data $45 (i32.const 4284) ",")
 (data $45.1 (i32.const 4296) "\02\00\00\00\0e\00\00\00o\00n\00e\00+\00t\00w\00o")
 (data $46 (i32.const 4332) "\1c")
 (data $46.1 (i32.const 4344) "\02\00\00\00\08\00\00\00l\00o\00s\00t")
 (data $47 (i32.const 4364) ",")
 (data $47.1 (i32.const 4376) "\02\00\00\00\18\00\00\00f\00i\00n\00a\00l\00l\00y\00 \00w\00i\00n\00s")
 (data $48 (i32.const 4412) "\1c")
 (data $48.1 (i32.const 4424) "\02\00\00\00\02\00\00\00z")
 (data $49 (i32.const 4444) "\1c")
 (data $49.1 (i32.const 4456) "\02\00\00\00\02\00\00\00d")
 (data $50 (i32.const 4476) "\1c")
 (data $50.1 (i32.const 4488) "\02\00\00\00\n\00\00\00a\00f\00t\00e\00r")
 (data $51 (i32.const 4508) ",")
 (data $51.1 (i32.const 4520) "\02\00\00\00\12\00\00\00z\00a\00f\00t\00e\00r\00f\00d\00f")
 (data $52 (i32.const 4556) "\1c")
 (data $52.1 (i32.const 4568) "\01")
 (data $53 (i32.const 4588) "\1c")
 (data $53.1 (i32.const 4600) "\02\00\00\00\02\00\00\00e")
 (data $54 (i32.const 4620) ",")
 (data $54.1 (i32.const 4632) "\02\00\00\00\1c\00\00\00I\00n\00v\00a\00l\00i\00d\00 \00l\00e\00n\00g\00t\00h")
 (data $55 (i32.const 4668) "|")
 (data $55.1 (i32.const 4680) "\02\00\00\00^\00\00\00E\00l\00e\00m\00e\00n\00t\00 \00t\00y\00p\00e\00 \00m\00u\00s\00t\00 \00b\00e\00 \00n\00u\00l\00l\00a\00b\00l\00e\00 \00i\00f\00 \00a\00r\00r\00a\00y\00 \00i\00s\00 \00h\00o\00l\00e\00y")
 (data $56 (i32.const 4796) "\1c")
 (data $56.1 (i32.const 4808) "\02\00\00\00\04\00\00\00e\000")
 (data $57 (i32.const 4828) "\1c")
 (data $57.1 (i32.const 4840) "\02\00\00\00\04\00\00\00e\001")
 (data $58 (i32.const 4860) "\1c")
 (data $58.1 (i32.const 4872) "\02\00\00\00\04\00\00\00e\002")
 (data $59 (i32.const 4892) "\1c")
 (data $59.1 (i32.const 4904) "\02\00\00\00\02\00\00\00v")
 (data $60 (i32.const 4924) "\1c")
 (data $60.1 (i32.const 4936) "\02\00\00\00\02\00\00\00!")
 (data $61 (i32.const 4956) "\1c")
 (data $61.1 (i32.const 4968) "\02\00\00\00\02\00\00\00q")
 (data $62 (i32.const 4988) "\1c")
 (data $62.1 (i32.const 5000) "\02\00\00\00\02\00\00\00c")
 (data $63 (i32.const 5024) "\r\00\00\00 \00\00\00 \00\00\00 \00\00\00\00\00\00\00\02A")
 (data $63.1 (i32.const 5060) "\02\t")
 (data $63.2 (i32.const 5076) " ")
 (table $0 3 3 funcref)
 (elem $0 (i32.const 1) $exceptions/semantics/test_capture_catch_var~anonymous|0 $exceptions/semantics/test_closures_in_try~anonymous|0)
 (tag $~lib/error (type $1) (param i32))
 (export "test_catch_basic" (func $exceptions/semantics/test_catch_basic))
 (export "test_finally_return" (func $exceptions/semantics/test_finally_return))
 (export "test_finally_uncaught" (func $exceptions/semantics/test_finally_uncaught))
 (export "test_finally_break_continue" (func $exceptions/semantics/test_finally_break_continue))
 (export "test_nested_finally" (func $exceptions/semantics/test_nested_finally))
 (export "test_rethrow" (func $exceptions/semantics/test_rethrow))
 (export "test_switch_in_try" (func $exceptions/semantics/test_switch_in_try))
 (export "test_capture_catch_var" (func $exceptions/semantics/test_capture_catch_var))
 (export "test_closures_in_try" (func $exceptions/semantics/test_closures_in_try))
 (export "test_many_finally_cycles" (func $exceptions/semantics/test_many_finally_cycles))
 (export "test_flow_after" (func $exceptions/semantics/test_flow_after))
 (export "test_this" (func $exceptions/semantics/test_this))
 (export "test_void_return" (func $exceptions/semantics/test_void_return))
 (export "memory" (memory $0))
 (start $~start)
 (func $~lib/string/String.__concat (param $0 i32) (param $1 i32) (result i32)
  (local $2 i32)
  (local $3 i32)
  (local $4 i32)
  global.get $~lib/memory/__stack_pointer
  i32.const 8
  i32.sub
  global.set $~lib/memory/__stack_pointer
  block $folding-inner0
   global.get $~lib/memory/__stack_pointer
   i32.const 5080
   i32.lt_s
   br_if $folding-inner0
   global.get $~lib/memory/__stack_pointer
   i64.const 0
   i64.store
   global.get $~lib/memory/__stack_pointer
   local.get $0
   i32.store
   global.get $~lib/memory/__stack_pointer
   local.get $1
   i32.store offset=4
   global.get $~lib/memory/__stack_pointer
   i32.const 8
   i32.sub
   global.set $~lib/memory/__stack_pointer
   global.get $~lib/memory/__stack_pointer
   i32.const 5080
   i32.lt_s
   br_if $folding-inner0
   global.get $~lib/memory/__stack_pointer
   i64.const 0
   i64.store
   global.get $~lib/memory/__stack_pointer
   local.get $0
   local.tee $2
   i32.store
   local.get $0
   i32.const 20
   i32.sub
   i32.load offset=16
   i32.const -2
   i32.and
   local.set $3
   global.get $~lib/memory/__stack_pointer
   local.get $1
   i32.store
   block $__inlined_func$~lib/string/String#concat$236
    local.get $1
    i32.const 20
    i32.sub
    i32.load offset=16
    i32.const -2
    i32.and
    local.tee $4
    local.get $3
    i32.add
    local.tee $0
    i32.eqz
    if
     global.get $~lib/memory/__stack_pointer
     i32.const 8
     i32.add
     global.set $~lib/memory/__stack_pointer
     i32.const 1056
     local.set $0
     br $__inlined_func$~lib/string/String#concat$236
    end
    global.get $~lib/memory/__stack_pointer
    local.get $0
    i32.const 2
    call $~lib/rt/itcms/__new
    local.tee $0
    i32.store offset=4
    local.get $0
    local.get $2
    local.get $3
    memory.copy
    local.get $0
    local.get $3
    i32.add
    local.get $1
    local.get $4
    memory.copy
    global.get $~lib/memory/__stack_pointer
    i32.const 8
    i32.add
    global.set $~lib/memory/__stack_pointer
   end
   global.get $~lib/memory/__stack_pointer
   i32.const 8
   i32.add
   global.set $~lib/memory/__stack_pointer
   local.get $0
   return
  end
  i32.const 37872
  i32.const 37920
  i32.const 1
  i32.const 1
  call $~lib/builtins/abort
  unreachable
 )
 (func $~lib/string/String.__eq (param $0 i32) (param $1 i32) (result i32)
  (local $2 i32)
  (local $3 i32)
  (local $4 i32)
  (local $5 i32)
  global.get $~lib/memory/__stack_pointer
  i32.const 8
  i32.sub
  global.set $~lib/memory/__stack_pointer
  global.get $~lib/memory/__stack_pointer
  i32.const 5080
  i32.lt_s
  if
   i32.const 37872
   i32.const 37920
   i32.const 1
   i32.const 1
   call $~lib/builtins/abort
   unreachable
  end
  global.get $~lib/memory/__stack_pointer
  i64.const 0
  i64.store
  local.get $0
  local.get $1
  i32.eq
  if
   global.get $~lib/memory/__stack_pointer
   i32.const 8
   i32.add
   global.set $~lib/memory/__stack_pointer
   i32.const 1
   return
  end
  block $folding-inner0
   local.get $1
   i32.eqz
   local.get $0
   i32.eqz
   i32.or
   br_if $folding-inner0
   global.get $~lib/memory/__stack_pointer
   local.get $0
   i32.store
   local.get $0
   i32.const 20
   i32.sub
   i32.load offset=16
   i32.const 1
   i32.shr_u
   local.set $3
   global.get $~lib/memory/__stack_pointer
   local.get $1
   i32.store
   local.get $3
   local.get $1
   i32.const 20
   i32.sub
   i32.load offset=16
   i32.const 1
   i32.shr_u
   i32.ne
   br_if $folding-inner0
   global.get $~lib/memory/__stack_pointer
   local.get $0
   i32.store
   local.get $0
   local.set $2
   global.get $~lib/memory/__stack_pointer
   local.get $1
   i32.store offset=4
   local.get $3
   local.tee $0
   i32.const 4
   i32.ge_u
   if (result i32)
    local.get $2
    i32.const 7
    i32.and
    local.get $1
    i32.const 7
    i32.and
    i32.or
   else
    i32.const 1
   end
   i32.eqz
   if
    loop $do-loop|0
     local.get $2
     i64.load
     local.get $1
     i64.load
     i64.eq
     if
      local.get $2
      i32.const 8
      i32.add
      local.set $2
      local.get $1
      i32.const 8
      i32.add
      local.set $1
      local.get $0
      i32.const 4
      i32.sub
      local.tee $0
      i32.const 4
      i32.ge_u
      br_if $do-loop|0
     end
    end
   end
   block $__inlined_func$~lib/util/string/compareImpl$106
    loop $while-continue|1
     local.get $0
     local.tee $3
     i32.const 1
     i32.sub
     local.set $0
     local.get $3
     if
      local.get $2
      i32.load16_u
      local.tee $5
      local.get $1
      i32.load16_u
      local.tee $4
      i32.sub
      local.set $3
      local.get $4
      local.get $5
      i32.ne
      br_if $__inlined_func$~lib/util/string/compareImpl$106
      local.get $2
      i32.const 2
      i32.add
      local.set $2
      local.get $1
      i32.const 2
      i32.add
      local.set $1
      br $while-continue|1
     end
    end
    i32.const 0
    local.set $3
   end
   global.get $~lib/memory/__stack_pointer
   i32.const 8
   i32.add
   global.set $~lib/memory/__stack_pointer
   local.get $3
   i32.eqz
   return
  end
  global.get $~lib/memory/__stack_pointer
  i32.const 8
  i32.add
  global.set $~lib/memory/__stack_pointer
  i32.const 0
 )
 (func $~lib/rt/itcms/__visit (param $0 i32)
  local.get $0
  i32.eqz
  if
   return
  end
  global.get $~lib/rt/itcms/white
  local.get $0
  i32.const 20
  i32.sub
  local.tee $0
  i32.load offset=4
  i32.const 3
  i32.and
  i32.eq
  if
   local.get $0
   call $~lib/rt/itcms/Object#makeGray
   global.get $~lib/rt/itcms/visitCount
   i32.const 1
   i32.add
   global.set $~lib/rt/itcms/visitCount
  end
 )
 (func $~lib/rt/itcms/__new (param $0 i32) (param $1 i32) (result i32)
  (local $2 i32)
  (local $3 i32)
  (local $4 i32)
  (local $5 i32)
  (local $6 i32)
  local.get $0
  i32.const 1073741804
  i32.ge_u
  if
   i32.const 0
   i32.const 1200
   call $~lib/error/Error#constructor
   throw $~lib/error
  end
  global.get $~lib/rt/itcms/total
  global.get $~lib/rt/itcms/threshold
  i32.ge_u
  if
   block $__inlined_func$~lib/rt/itcms/interrupt$69
    i32.const 2048
    local.set $2
    loop $do-loop|0
     local.get $2
     call $~lib/rt/itcms/step
     i32.sub
     local.set $2
     global.get $~lib/rt/itcms/state
     i32.eqz
     if
      global.get $~lib/rt/itcms/total
      i32.const 1
      i32.shl
      i32.const 1024
      i32.add
      global.set $~lib/rt/itcms/threshold
      br $__inlined_func$~lib/rt/itcms/interrupt$69
     end
     local.get $2
     i32.const 0
     i32.gt_s
     br_if $do-loop|0
    end
    global.get $~lib/rt/itcms/total
    global.get $~lib/rt/itcms/total
    global.get $~lib/rt/itcms/threshold
    i32.sub
    i32.const 1024
    i32.lt_u
    i32.const 10
    i32.shl
    i32.add
    global.set $~lib/rt/itcms/threshold
   end
  end
  global.get $~lib/rt/tlsf/ROOT
  i32.eqz
  if
   call $~lib/rt/tlsf/initialize
  end
  global.get $~lib/rt/tlsf/ROOT
  local.set $4
  local.get $0
  i32.const 16
  i32.add
  local.tee $2
  i32.const 1073741820
  i32.gt_u
  if
   i32.const 0
   i32.const 1200
   call $~lib/error/Error#constructor
   throw $~lib/error
  end
  local.get $4
  local.get $2
  i32.const 12
  i32.le_u
  if (result i32)
   i32.const 12
  else
   local.get $2
   i32.const 19
   i32.add
   i32.const -16
   i32.and
   i32.const 4
   i32.sub
  end
  local.tee $5
  call $~lib/rt/tlsf/searchBlock
  local.tee $2
  i32.eqz
  if
   local.get $5
   i32.const 256
   i32.ge_u
   if (result i32)
    local.get $5
    i32.const 536870910
    i32.lt_u
    if (result i32)
     local.get $5
     i32.const 1
     i32.const 27
     local.get $5
     i32.clz
     i32.sub
     i32.shl
     i32.add
     i32.const 1
     i32.sub
    else
     local.get $5
    end
   else
    local.get $5
   end
   i32.const 4
   local.get $4
   i32.load offset=1568
   memory.size
   local.tee $2
   i32.const 16
   i32.shl
   i32.const 4
   i32.sub
   i32.ne
   i32.shl
   i32.add
   i32.const 65535
   i32.add
   i32.const -65536
   i32.and
   i32.const 16
   i32.shr_u
   local.set $3
   local.get $2
   local.get $3
   local.get $2
   local.get $3
   i32.gt_s
   select
   memory.grow
   i32.const 0
   i32.lt_s
   if
    local.get $3
    memory.grow
    i32.const 0
    i32.lt_s
    if
     unreachable
    end
   end
   local.get $4
   local.get $2
   i32.const 16
   i32.shl
   memory.size
   i64.extend_i32_s
   i64.const 16
   i64.shl
   call $~lib/rt/tlsf/addMemory
   local.get $4
   local.get $5
   call $~lib/rt/tlsf/searchBlock
   local.tee $2
   i32.eqz
   if
    i32.const 0
    i32.const 1488
    i32.const 499
    i32.const 16
    call $~lib/builtins/abort
    unreachable
   end
  end
  local.get $5
  local.get $2
  i32.load
  i32.const -4
  i32.and
  i32.gt_u
  if
   i32.const 0
   i32.const 1488
   i32.const 501
   i32.const 14
   call $~lib/builtins/abort
   unreachable
  end
  local.get $4
  local.get $2
  call $~lib/rt/tlsf/removeBlock
  local.get $2
  i32.load
  local.set $6
  local.get $5
  i32.const 4
  i32.add
  i32.const 15
  i32.and
  if
   i32.const 0
   i32.const 1488
   i32.const 361
   i32.const 14
   call $~lib/builtins/abort
   unreachable
  end
  local.get $6
  i32.const -4
  i32.and
  local.get $5
  i32.sub
  local.tee $3
  i32.const 16
  i32.ge_u
  if
   local.get $2
   local.get $5
   local.get $6
   i32.const 2
   i32.and
   i32.or
   i32.store
   local.get $2
   i32.const 4
   i32.add
   local.get $5
   i32.add
   local.tee $5
   local.get $3
   i32.const 4
   i32.sub
   i32.const 1
   i32.or
   i32.store
   local.get $4
   local.get $5
   call $~lib/rt/tlsf/insertBlock
  else
   local.get $2
   local.get $6
   i32.const -2
   i32.and
   i32.store
   local.get $2
   i32.const 4
   i32.add
   local.get $2
   i32.load
   i32.const -4
   i32.and
   i32.add
   local.tee $3
   local.get $3
   i32.load
   i32.const -3
   i32.and
   i32.store
  end
  local.get $2
  local.get $1
  i32.store offset=12
  local.get $2
  local.get $0
  i32.store offset=16
  global.get $~lib/rt/itcms/fromSpace
  local.tee $1
  i32.load offset=8
  local.set $3
  local.get $2
  local.get $1
  global.get $~lib/rt/itcms/white
  i32.or
  i32.store offset=4
  local.get $2
  local.get $3
  i32.store offset=8
  local.get $3
  local.get $2
  local.get $3
  i32.load offset=4
  i32.const 3
  i32.and
  i32.or
  i32.store offset=4
  local.get $1
  local.get $2
  i32.store offset=8
  global.get $~lib/rt/itcms/total
  local.get $2
  i32.load
  i32.const -4
  i32.and
  i32.const 4
  i32.add
  i32.add
  global.set $~lib/rt/itcms/total
  local.get $2
  i32.const 20
  i32.add
  local.tee $1
  i32.const 0
  local.get $0
  memory.fill
  local.get $1
 )
 (func $~lib/rt/itcms/__link (param $0 i32) (param $1 i32) (param $2 i32)
  (local $3 i32)
  local.get $1
  i32.eqz
  if
   return
  end
  local.get $0
  i32.eqz
  if
   i32.const 0
   i32.const 1296
   i32.const 295
   i32.const 14
   call $~lib/builtins/abort
   unreachable
  end
  global.get $~lib/rt/itcms/white
  local.get $1
  i32.const 20
  i32.sub
  local.tee $1
  i32.load offset=4
  i32.const 3
  i32.and
  i32.eq
  if
   local.get $0
   i32.const 20
   i32.sub
   local.tee $0
   i32.load offset=4
   i32.const 3
   i32.and
   local.tee $3
   global.get $~lib/rt/itcms/white
   i32.eqz
   i32.eq
   if
    local.get $0
    local.get $1
    local.get $2
    select
    call $~lib/rt/itcms/Object#makeGray
   else
    global.get $~lib/rt/itcms/state
    i32.const 1
    i32.eq
    local.get $3
    i32.const 3
    i32.eq
    i32.and
    if
     local.get $1
     call $~lib/rt/itcms/Object#makeGray
    end
   end
  end
 )
 (func $~lib/error/Error#constructor (param $0 i32) (param $1 i32) (result i32)
  global.get $~lib/memory/__stack_pointer
  i32.const 12
  i32.sub
  global.set $~lib/memory/__stack_pointer
  global.get $~lib/memory/__stack_pointer
  i32.const 5080
  i32.lt_s
  if
   i32.const 37872
   i32.const 37920
   i32.const 1
   i32.const 1
   call $~lib/builtins/abort
   unreachable
  end
  global.get $~lib/memory/__stack_pointer
  i64.const 0
  i64.store
  global.get $~lib/memory/__stack_pointer
  i32.const 0
  i32.store offset=8
  local.get $0
  i32.eqz
  if
   global.get $~lib/memory/__stack_pointer
   i32.const 12
   i32.const 5
   call $~lib/rt/itcms/__new
   local.tee $0
   i32.store
  end
  global.get $~lib/memory/__stack_pointer
  local.get $0
  i32.store offset=4
  global.get $~lib/memory/__stack_pointer
  local.get $1
  i32.store offset=8
  local.get $0
  local.get $1
  i32.store offset=8
  local.get $0
  local.get $1
  i32.const 0
  call $~lib/rt/itcms/__link
  global.get $~lib/memory/__stack_pointer
  local.get $0
  i32.store offset=4
  local.get $0
  i32.const 1552
  i32.store
  local.get $0
  i32.const 1552
  i32.const 0
  call $~lib/rt/itcms/__link
  global.get $~lib/memory/__stack_pointer
  local.get $0
  i32.store offset=4
  local.get $0
  i32.const 1056
  i32.store offset=4
  local.get $0
  i32.const 1056
  i32.const 0
  call $~lib/rt/itcms/__link
  global.get $~lib/memory/__stack_pointer
  i32.const 12
  i32.add
  global.set $~lib/memory/__stack_pointer
  local.get $0
 )
 (func $exceptions/semantics/thrower (param $0 i32)
  global.get $~lib/memory/__stack_pointer
  i32.const 4
  i32.sub
  global.set $~lib/memory/__stack_pointer
  global.get $~lib/memory/__stack_pointer
  i32.const 5080
  i32.lt_s
  if
   i32.const 37872
   i32.const 37920
   i32.const 1
   i32.const 1
   call $~lib/builtins/abort
   unreachable
  end
  global.get $~lib/memory/__stack_pointer
  i32.const 0
  i32.store
  global.get $~lib/memory/__stack_pointer
  local.get $0
  i32.store
  i32.const 0
  local.get $0
  call $~lib/error/Error#constructor
  throw $~lib/error
 )
 (func $~lib/number/I32#toString (param $0 i32) (result i32)
  (local $1 i32)
  (local $2 i32)
  (local $3 i32)
  (local $4 i32)
  (local $5 i32)
  global.get $~lib/memory/__stack_pointer
  i32.const 4
  i32.sub
  global.set $~lib/memory/__stack_pointer
  global.get $~lib/memory/__stack_pointer
  i32.const 5080
  i32.lt_s
  if
   i32.const 37872
   i32.const 37920
   i32.const 1
   i32.const 1
   call $~lib/builtins/abort
   unreachable
  end
  global.get $~lib/memory/__stack_pointer
  i32.const 0
  i32.store
  block $__inlined_func$~lib/util/number/itoa32$73
   local.get $0
   i32.eqz
   if
    global.get $~lib/memory/__stack_pointer
    i32.const 4
    i32.add
    global.set $~lib/memory/__stack_pointer
    i32.const 1760
    local.set $2
    br $__inlined_func$~lib/util/number/itoa32$73
   end
   global.get $~lib/memory/__stack_pointer
   i32.const 0
   local.get $0
   i32.sub
   local.get $0
   local.get $0
   i32.const 31
   i32.shr_u
   i32.const 1
   i32.shl
   local.tee $3
   select
   local.tee $0
   i32.const 100000
   i32.lt_u
   if (result i32)
    local.get $0
    i32.const 100
    i32.lt_u
    if (result i32)
     local.get $0
     i32.const 10
     i32.ge_u
     i32.const 1
     i32.add
    else
     local.get $0
     i32.const 10000
     i32.ge_u
     i32.const 3
     i32.add
     local.get $0
     i32.const 1000
     i32.ge_u
     i32.add
    end
   else
    local.get $0
    i32.const 10000000
    i32.lt_u
    if (result i32)
     local.get $0
     i32.const 1000000
     i32.ge_u
     i32.const 6
     i32.add
    else
     local.get $0
     i32.const 1000000000
     i32.ge_u
     i32.const 8
     i32.add
     local.get $0
     i32.const 100000000
     i32.ge_u
     i32.add
    end
   end
   local.tee $1
   i32.const 1
   i32.shl
   local.get $3
   i32.add
   i32.const 2
   call $~lib/rt/itcms/__new
   local.tee $2
   i32.store
   local.get $2
   local.get $3
   i32.add
   local.set $5
   loop $while-continue|0
    local.get $0
    i32.const 10000
    i32.ge_u
    if
     local.get $0
     i32.const 10000
     i32.rem_u
     local.set $4
     local.get $0
     i32.const 10000
     i32.div_u
     local.set $0
     local.get $5
     local.get $1
     i32.const 4
     i32.sub
     local.tee $1
     i32.const 1
     i32.shl
     i32.add
     local.get $4
     i32.const 100
     i32.div_u
     i32.const 2
     i32.shl
     i32.const 1772
     i32.add
     i64.load32_u
     local.get $4
     i32.const 100
     i32.rem_u
     i32.const 2
     i32.shl
     i32.const 1772
     i32.add
     i64.load32_u
     i64.const 32
     i64.shl
     i64.or
     i64.store
     br $while-continue|0
    end
   end
   local.get $0
   i32.const 100
   i32.ge_u
   if
    local.get $5
    local.get $1
    i32.const 2
    i32.sub
    local.tee $1
    i32.const 1
    i32.shl
    i32.add
    local.get $0
    i32.const 100
    i32.rem_u
    i32.const 2
    i32.shl
    i32.const 1772
    i32.add
    i32.load
    i32.store
    local.get $0
    i32.const 100
    i32.div_u
    local.set $0
   end
   local.get $0
   i32.const 10
   i32.ge_u
   if
    local.get $5
    local.get $1
    i32.const 2
    i32.sub
    i32.const 1
    i32.shl
    i32.add
    local.get $0
    i32.const 2
    i32.shl
    i32.const 1772
    i32.add
    i32.load
    i32.store
   else
    local.get $5
    local.get $1
    i32.const 1
    i32.sub
    i32.const 1
    i32.shl
    i32.add
    local.get $0
    i32.const 48
    i32.add
    i32.store16
   end
   local.get $3
   if
    local.get $2
    i32.const 45
    i32.store16
   end
   global.get $~lib/memory/__stack_pointer
   i32.const 4
   i32.add
   global.set $~lib/memory/__stack_pointer
  end
  local.get $2
 )
 (func $~lib/rt/itcms/step (result i32)
  (local $0 i32)
  (local $1 i32)
  (local $2 i32)
  block $break|0
   block $case2|0
    block $case1|0
     block $case0|0
      global.get $~lib/rt/itcms/state
      br_table $case0|0 $case1|0 $case2|0 $break|0
     end
     i32.const 1
     global.set $~lib/rt/itcms/state
     i32.const 0
     global.set $~lib/rt/itcms/visitCount
     call $~lib/rt/itcms/visitRoots
     global.get $~lib/rt/itcms/toSpace
     global.set $~lib/rt/itcms/iter
     global.get $~lib/rt/itcms/visitCount
     return
    end
    global.get $~lib/rt/itcms/white
    i32.eqz
    local.set $1
    global.get $~lib/rt/itcms/iter
    i32.load offset=4
    i32.const -4
    i32.and
    local.set $0
    loop $while-continue|1
     local.get $0
     global.get $~lib/rt/itcms/toSpace
     i32.ne
     if
      local.get $0
      global.set $~lib/rt/itcms/iter
      local.get $1
      local.get $0
      i32.load offset=4
      local.tee $2
      i32.const 3
      i32.and
      i32.ne
      if
       local.get $0
       local.get $2
       i32.const -4
       i32.and
       local.get $1
       i32.or
       i32.store offset=4
       i32.const 0
       global.set $~lib/rt/itcms/visitCount
       local.get $0
       i32.const 20
       i32.add
       call $~lib/rt/__visit_members
       global.get $~lib/rt/itcms/visitCount
       return
      end
      local.get $0
      i32.load offset=4
      i32.const -4
      i32.and
      local.set $0
      br $while-continue|1
     end
    end
    i32.const 0
    global.set $~lib/rt/itcms/visitCount
    call $~lib/rt/itcms/visitRoots
    global.get $~lib/rt/itcms/toSpace
    global.get $~lib/rt/itcms/iter
    i32.load offset=4
    i32.const -4
    i32.and
    i32.eq
    if
     global.get $~lib/memory/__stack_pointer
     local.set $0
     loop $while-continue|0
      local.get $0
      i32.const 37848
      i32.lt_u
      if
       local.get $0
       i32.load
       call $~lib/rt/itcms/__visit
       local.get $0
       i32.const 4
       i32.add
       local.set $0
       br $while-continue|0
      end
     end
     global.get $~lib/rt/itcms/iter
     i32.load offset=4
     i32.const -4
     i32.and
     local.set $0
     loop $while-continue|2
      local.get $0
      global.get $~lib/rt/itcms/toSpace
      i32.ne
      if
       local.get $1
       local.get $0
       i32.load offset=4
       local.tee $2
       i32.const 3
       i32.and
       i32.ne
       if
        local.get $0
        local.get $2
        i32.const -4
        i32.and
        local.get $1
        i32.or
        i32.store offset=4
        local.get $0
        i32.const 20
        i32.add
        call $~lib/rt/__visit_members
       end
       local.get $0
       i32.load offset=4
       i32.const -4
       i32.and
       local.set $0
       br $while-continue|2
      end
     end
     global.get $~lib/rt/itcms/fromSpace
     local.set $0
     global.get $~lib/rt/itcms/toSpace
     global.set $~lib/rt/itcms/fromSpace
     local.get $0
     global.set $~lib/rt/itcms/toSpace
     local.get $1
     global.set $~lib/rt/itcms/white
     local.get $0
     i32.load offset=4
     i32.const -4
     i32.and
     global.set $~lib/rt/itcms/iter
     i32.const 2
     global.set $~lib/rt/itcms/state
    end
    global.get $~lib/rt/itcms/visitCount
    return
   end
   global.get $~lib/rt/itcms/iter
   local.tee $0
   global.get $~lib/rt/itcms/toSpace
   i32.ne
   if
    local.get $0
    i32.load offset=4
    local.tee $1
    i32.const -4
    i32.and
    global.set $~lib/rt/itcms/iter
    global.get $~lib/rt/itcms/white
    i32.eqz
    local.get $1
    i32.const 3
    i32.and
    i32.ne
    if
     i32.const 0
     i32.const 1296
     i32.const 229
     i32.const 20
     call $~lib/builtins/abort
     unreachable
    end
    local.get $0
    i32.const 37848
    i32.lt_u
    if
     local.get $0
     i32.const 0
     i32.store offset=4
     local.get $0
     i32.const 0
     i32.store offset=8
    else
     global.get $~lib/rt/itcms/total
     local.get $0
     i32.load
     i32.const -4
     i32.and
     i32.const 4
     i32.add
     i32.sub
     global.set $~lib/rt/itcms/total
     local.get $0
     i32.const 4
     i32.add
     local.tee $0
     i32.const 37848
     i32.ge_u
     if
      global.get $~lib/rt/tlsf/ROOT
      i32.eqz
      if
       call $~lib/rt/tlsf/initialize
      end
      global.get $~lib/rt/tlsf/ROOT
      local.get $0
      i32.const 4
      i32.sub
      local.set $2
      local.get $0
      i32.const 15
      i32.and
      i32.const 1
      local.get $0
      select
      if (result i32)
       i32.const 1
      else
       local.get $2
       i32.load
       i32.const 1
       i32.and
      end
      if
       i32.const 0
       i32.const 1488
       i32.const 562
       i32.const 3
       call $~lib/builtins/abort
       unreachable
      end
      local.get $2
      local.get $2
      i32.load
      i32.const 1
      i32.or
      i32.store
      local.get $2
      call $~lib/rt/tlsf/insertBlock
     end
    end
    i32.const 10
    return
   end
   global.get $~lib/rt/itcms/toSpace
   global.get $~lib/rt/itcms/toSpace
   i32.store offset=4
   global.get $~lib/rt/itcms/toSpace
   global.get $~lib/rt/itcms/toSpace
   i32.store offset=8
   i32.const 0
   global.set $~lib/rt/itcms/state
  end
  i32.const 0
 )
 (func $exceptions/semantics/churn (param $0 i32)
  (local $1 i32)
  (local $2 i32)
  (local $3 i32)
  global.get $~lib/memory/__stack_pointer
  i32.const 8
  i32.sub
  global.set $~lib/memory/__stack_pointer
  global.get $~lib/memory/__stack_pointer
  i32.const 5080
  i32.lt_s
  if
   i32.const 37872
   i32.const 37920
   i32.const 1
   i32.const 1
   call $~lib/builtins/abort
   unreachable
  end
  global.get $~lib/memory/__stack_pointer
  i64.const 0
  i64.store
  loop $for-loop|0
   local.get $0
   local.get $1
   i32.gt_s
   if
    global.get $~lib/memory/__stack_pointer
    local.get $1
    call $~lib/number/I32#toString
    local.set $2
    global.get $~lib/memory/__stack_pointer
    local.get $2
    i32.store
    i32.const 3776
    local.get $2
    call $~lib/string/String.__concat
    i32.store offset=4
    local.get $1
    i32.const 1
    i32.add
    local.set $1
    br $for-loop|0
   end
  end
  global.get $~lib/memory/__stack_pointer
  i32.const 8
  i32.add
  global.set $~lib/memory/__stack_pointer
 )
 (func $~lib/rt/tlsf/removeBlock (param $0 i32) (param $1 i32)
  (local $2 i32)
  (local $3 i32)
  (local $4 i32)
  (local $5 i32)
  local.get $1
  i32.load
  local.tee $3
  i32.const 1
  i32.and
  i32.eqz
  if
   i32.const 0
   i32.const 1488
   i32.const 268
   i32.const 14
   call $~lib/builtins/abort
   unreachable
  end
  local.get $3
  i32.const -4
  i32.and
  local.tee $3
  i32.const 12
  i32.lt_u
  if
   i32.const 0
   i32.const 1488
   i32.const 270
   i32.const 14
   call $~lib/builtins/abort
   unreachable
  end
  local.get $3
  i32.const 256
  i32.lt_u
  if (result i32)
   local.get $3
   i32.const 4
   i32.shr_u
  else
   i32.const 31
   i32.const 1073741820
   local.get $3
   local.get $3
   i32.const 1073741820
   i32.ge_u
   select
   local.tee $3
   i32.clz
   i32.sub
   local.tee $4
   i32.const 7
   i32.sub
   local.set $2
   local.get $3
   local.get $4
   i32.const 4
   i32.sub
   i32.shr_u
   i32.const 16
   i32.xor
  end
  local.tee $3
  i32.const 16
  i32.lt_u
  local.get $2
  i32.const 23
  i32.lt_u
  i32.and
  i32.eqz
  if
   i32.const 0
   i32.const 1488
   i32.const 284
   i32.const 14
   call $~lib/builtins/abort
   unreachable
  end
  local.get $1
  i32.load offset=8
  local.set $5
  local.get $1
  i32.load offset=4
  local.tee $4
  if
   local.get $4
   local.get $5
   i32.store offset=8
  end
  local.get $5
  if
   local.get $5
   local.get $4
   i32.store offset=4
  end
  local.get $1
  local.get $0
  local.get $2
  i32.const 4
  i32.shl
  local.get $3
  i32.add
  i32.const 2
  i32.shl
  i32.add
  local.tee $1
  i32.load offset=96
  i32.eq
  if
   local.get $1
   local.get $5
   i32.store offset=96
   local.get $5
   i32.eqz
   if
    local.get $0
    local.get $2
    i32.const 2
    i32.shl
    i32.add
    local.tee $1
    i32.load offset=4
    i32.const -2
    local.get $3
    i32.rotl
    i32.and
    local.set $3
    local.get $1
    local.get $3
    i32.store offset=4
    local.get $3
    i32.eqz
    if
     local.get $0
     local.get $0
     i32.load
     i32.const -2
     local.get $2
     i32.rotl
     i32.and
     i32.store
    end
   end
  end
 )
 (func $~lib/rt/tlsf/insertBlock (param $0 i32) (param $1 i32)
  (local $2 i32)
  (local $3 i32)
  (local $4 i32)
  (local $5 i32)
  (local $6 i32)
  local.get $1
  i32.eqz
  if
   i32.const 0
   i32.const 1488
   i32.const 201
   i32.const 14
   call $~lib/builtins/abort
   unreachable
  end
  local.get $1
  i32.load
  local.tee $3
  i32.const 1
  i32.and
  i32.eqz
  if
   i32.const 0
   i32.const 1488
   i32.const 203
   i32.const 14
   call $~lib/builtins/abort
   unreachable
  end
  local.get $1
  i32.const 4
  i32.add
  local.get $1
  i32.load
  i32.const -4
  i32.and
  i32.add
  local.tee $4
  i32.load
  local.tee $2
  i32.const 1
  i32.and
  if
   local.get $0
   local.get $4
   call $~lib/rt/tlsf/removeBlock
   local.get $1
   local.get $3
   i32.const 4
   i32.add
   local.get $2
   i32.const -4
   i32.and
   i32.add
   local.tee $3
   i32.store
   local.get $1
   i32.const 4
   i32.add
   local.get $1
   i32.load
   i32.const -4
   i32.and
   i32.add
   local.tee $4
   i32.load
   local.set $2
  end
  local.get $3
  i32.const 2
  i32.and
  if
   local.get $1
   i32.const 4
   i32.sub
   i32.load
   local.tee $1
   i32.load
   local.tee $6
   i32.const 1
   i32.and
   i32.eqz
   if
    i32.const 0
    i32.const 1488
    i32.const 221
    i32.const 16
    call $~lib/builtins/abort
    unreachable
   end
   local.get $0
   local.get $1
   call $~lib/rt/tlsf/removeBlock
   local.get $1
   local.get $6
   i32.const 4
   i32.add
   local.get $3
   i32.const -4
   i32.and
   i32.add
   local.tee $3
   i32.store
  end
  local.get $4
  local.get $2
  i32.const 2
  i32.or
  i32.store
  local.get $3
  i32.const -4
  i32.and
  local.tee $2
  i32.const 12
  i32.lt_u
  if
   i32.const 0
   i32.const 1488
   i32.const 233
   i32.const 14
   call $~lib/builtins/abort
   unreachable
  end
  local.get $4
  local.get $1
  i32.const 4
  i32.add
  local.get $2
  i32.add
  i32.ne
  if
   i32.const 0
   i32.const 1488
   i32.const 234
   i32.const 14
   call $~lib/builtins/abort
   unreachable
  end
  local.get $4
  i32.const 4
  i32.sub
  local.get $1
  i32.store
  local.get $2
  i32.const 256
  i32.lt_u
  if (result i32)
   local.get $2
   i32.const 4
   i32.shr_u
  else
   i32.const 31
   i32.const 1073741820
   local.get $2
   local.get $2
   i32.const 1073741820
   i32.ge_u
   select
   local.tee $2
   i32.clz
   i32.sub
   local.tee $3
   i32.const 7
   i32.sub
   local.set $5
   local.get $2
   local.get $3
   i32.const 4
   i32.sub
   i32.shr_u
   i32.const 16
   i32.xor
  end
  local.tee $2
  i32.const 16
  i32.lt_u
  local.get $5
  i32.const 23
  i32.lt_u
  i32.and
  i32.eqz
  if
   i32.const 0
   i32.const 1488
   i32.const 251
   i32.const 14
   call $~lib/builtins/abort
   unreachable
  end
  local.get $0
  local.get $5
  i32.const 4
  i32.shl
  local.get $2
  i32.add
  i32.const 2
  i32.shl
  i32.add
  i32.load offset=96
  local.set $3
  local.get $1
  i32.const 0
  i32.store offset=4
  local.get $1
  local.get $3
  i32.store offset=8
  local.get $3
  if
   local.get $3
   local.get $1
   i32.store offset=4
  end
  local.get $0
  local.get $5
  i32.const 4
  i32.shl
  local.get $2
  i32.add
  i32.const 2
  i32.shl
  i32.add
  local.get $1
  i32.store offset=96
  local.get $0
  local.get $0
  i32.load
  i32.const 1
  local.get $5
  i32.shl
  i32.or
  i32.store
  local.get $0
  local.get $5
  i32.const 2
  i32.shl
  i32.add
  local.tee $0
  local.get $0
  i32.load offset=4
  i32.const 1
  local.get $2
  i32.shl
  i32.or
  i32.store offset=4
 )
 (func $~lib/rt/itcms/__collect
  global.get $~lib/rt/itcms/state
  i32.const 0
  i32.gt_s
  if
   loop $while-continue|0
    global.get $~lib/rt/itcms/state
    if
     call $~lib/rt/itcms/step
     drop
     br $while-continue|0
    end
   end
  end
  call $~lib/rt/itcms/step
  drop
  loop $while-continue|1
   global.get $~lib/rt/itcms/state
   if
    call $~lib/rt/itcms/step
    drop
    br $while-continue|1
   end
  end
  global.get $~lib/rt/itcms/total
  i64.extend_i32_u
  i64.const 200
  i64.mul
  i64.const 100
  i64.div_u
  i32.wrap_i64
  i32.const 1024
  i32.add
  global.set $~lib/rt/itcms/threshold
 )
 (func $~lib/rt/itcms/Object#makeGray (param $0 i32)
  (local $1 i32)
  (local $2 i32)
  (local $3 i32)
  local.get $0
  global.get $~lib/rt/itcms/iter
  i32.eq
  if
   local.get $0
   i32.load offset=8
   local.tee $1
   i32.eqz
   if
    i32.const 0
    i32.const 1296
    i32.const 148
    i32.const 30
    call $~lib/builtins/abort
    unreachable
   end
   local.get $1
   global.set $~lib/rt/itcms/iter
  end
  block $__inlined_func$~lib/rt/itcms/Object#unlink$229
   local.get $0
   i32.load offset=4
   i32.const -4
   i32.and
   local.tee $1
   i32.eqz
   if
    local.get $0
    i32.load offset=8
    i32.eqz
    local.get $0
    i32.const 37848
    i32.lt_u
    i32.and
    i32.eqz
    if
     i32.const 0
     i32.const 1296
     i32.const 128
     i32.const 18
     call $~lib/builtins/abort
     unreachable
    end
    br $__inlined_func$~lib/rt/itcms/Object#unlink$229
   end
   local.get $0
   i32.load offset=8
   local.tee $2
   i32.eqz
   if
    i32.const 0
    i32.const 1296
    i32.const 132
    i32.const 16
    call $~lib/builtins/abort
    unreachable
   end
   local.get $1
   local.get $2
   i32.store offset=8
   local.get $2
   local.get $1
   local.get $2
   i32.load offset=4
   i32.const 3
   i32.and
   i32.or
   i32.store offset=4
  end
  global.get $~lib/rt/itcms/toSpace
  local.set $2
  local.get $0
  i32.load offset=12
  local.tee $1
  i32.const 2
  i32.le_u
  if (result i32)
   i32.const 1
  else
   local.get $1
   i32.const 5024
   i32.load
   i32.gt_u
   if
    i32.const 0
    i32.const 1392
    call $~lib/error/Error#constructor
    throw $~lib/error
   end
   local.get $1
   i32.const 2
   i32.shl
   i32.const 5028
   i32.add
   i32.load
   i32.const 32
   i32.and
  end
  local.set $3
  local.get $2
  i32.load offset=8
  local.set $1
  local.get $0
  global.get $~lib/rt/itcms/white
  i32.eqz
  i32.const 2
  local.get $3
  select
  local.get $2
  i32.or
  i32.store offset=4
  local.get $0
  local.get $1
  i32.store offset=8
  local.get $1
  local.get $0
  local.get $1
  i32.load offset=4
  i32.const 3
  i32.and
  i32.or
  i32.store offset=4
  local.get $2
  local.get $0
  i32.store offset=8
 )
 (func $~lib/rt/__visit_members (param $0 i32)
  (local $1 i32)
  (local $2 i32)
  (local $3 i32)
  block $folding-inner2
   block $folding-inner1
    block $folding-inner0
     block $invalid
      block $exceptions/semantics/Holder
       block $~lib/function/Function<%28%29=>void>
        block $~lib/function/Function<%28%29=>~lib/string/String>
         block $~lib/closure/ClosureEnv
          block $~lib/array/Array<i32>
           block $~lib/array/Array<%28%29=>~lib/string/String>
            block $~lib/arraybuffer/ArrayBufferView
             block $~lib/string/String
              block $~lib/arraybuffer/ArrayBuffer
               block $~lib/object/Object
                local.get $0
                i32.const 8
                i32.sub
                i32.load
                br_table $~lib/object/Object $~lib/arraybuffer/ArrayBuffer $~lib/string/String $~lib/arraybuffer/ArrayBufferView $~lib/array/Array<%28%29=>~lib/string/String> $folding-inner2 $folding-inner2 $folding-inner2 $~lib/array/Array<i32> $~lib/closure/ClosureEnv $~lib/function/Function<%28%29=>~lib/string/String> $~lib/function/Function<%28%29=>void> $exceptions/semantics/Holder $invalid
               end
               return
              end
              return
             end
             return
            end
            local.get $0
            i32.load
            call $~lib/rt/itcms/__visit
            return
           end
           global.get $~lib/memory/__stack_pointer
           i32.const 4
           i32.sub
           global.set $~lib/memory/__stack_pointer
           global.get $~lib/memory/__stack_pointer
           i32.const 5080
           i32.lt_s
           br_if $folding-inner0
           global.get $~lib/memory/__stack_pointer
           i32.const 0
           i32.store
           global.get $~lib/memory/__stack_pointer
           local.get $0
           i32.store
           local.get $0
           i32.load offset=4
           local.set $1
           global.get $~lib/memory/__stack_pointer
           local.get $0
           i32.store
           local.get $1
           local.get $0
           i32.load offset=12
           i32.const 2
           i32.shl
           i32.add
           local.set $2
           loop $while-continue|0
            local.get $1
            local.get $2
            i32.lt_u
            if
             local.get $1
             i32.load
             local.tee $3
             if
              local.get $3
              call $~lib/rt/itcms/__visit
             end
             local.get $1
             i32.const 4
             i32.add
             local.set $1
             br $while-continue|0
            end
           end
           br $folding-inner1
          end
          global.get $~lib/memory/__stack_pointer
          i32.const 4
          i32.sub
          global.set $~lib/memory/__stack_pointer
          global.get $~lib/memory/__stack_pointer
          i32.const 5080
          i32.lt_s
          br_if $folding-inner0
          global.get $~lib/memory/__stack_pointer
          i32.const 0
          i32.store
          br $folding-inner1
         end
         local.get $0
         i32.load
         call $~lib/rt/itcms/__visit
         local.get $0
         i32.load offset=4
         local.set $1
         local.get $0
         i32.const 8
         i32.add
         local.set $0
         loop $while-continue|01
          local.get $1
          if
           local.get $0
           local.get $1
           i32.ctz
           i32.const 2
           i32.shl
           i32.add
           i32.load
           call $~lib/rt/itcms/__visit
           local.get $1
           local.get $1
           i32.const 1
           i32.sub
           i32.and
           local.set $1
           br $while-continue|01
          end
         end
         return
        end
        local.get $0
        call $~lib/function/Function<%28%29=>~lib/string/String>~visit
        return
       end
       local.get $0
       call $~lib/function/Function<%28%29=>~lib/string/String>~visit
       return
      end
      return
     end
     unreachable
    end
    i32.const 37872
    i32.const 37920
    i32.const 1
    i32.const 1
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   local.get $0
   i32.store
   local.get $0
   i32.load
   call $~lib/rt/itcms/__visit
   global.get $~lib/memory/__stack_pointer
   i32.const 4
   i32.add
   global.set $~lib/memory/__stack_pointer
   return
  end
  local.get $0
  i32.load
  call $~lib/rt/itcms/__visit
  local.get $0
  i32.load offset=4
  call $~lib/rt/itcms/__visit
  local.get $0
  i32.load offset=8
  call $~lib/rt/itcms/__visit
 )
 (func $~lib/array/Array<%28%29=>~lib/string/String>#__get (param $0 i32) (param $1 i32) (result i32)
  global.get $~lib/memory/__stack_pointer
  i32.const 8
  i32.sub
  global.set $~lib/memory/__stack_pointer
  global.get $~lib/memory/__stack_pointer
  i32.const 5080
  i32.lt_s
  if
   i32.const 37872
   i32.const 37920
   i32.const 1
   i32.const 1
   call $~lib/builtins/abort
   unreachable
  end
  global.get $~lib/memory/__stack_pointer
  i64.const 0
  i64.store
  global.get $~lib/memory/__stack_pointer
  local.get $0
  i32.store
  local.get $1
  local.get $0
  i32.load offset=12
  i32.ge_u
  if
   i32.const 1392
   call $~lib/error/RangeError#constructor
   throw $~lib/error
  end
  global.get $~lib/memory/__stack_pointer
  local.get $0
  i32.store
  global.get $~lib/memory/__stack_pointer
  local.get $0
  i32.load offset=4
  local.get $1
  i32.const 2
  i32.shl
  i32.add
  i32.load
  local.tee $0
  i32.store offset=4
  local.get $0
  i32.eqz
  if
   i32.const 0
   i32.const 4688
   call $~lib/error/Error#constructor
   throw $~lib/error
  end
  global.get $~lib/memory/__stack_pointer
  i32.const 8
  i32.add
  global.set $~lib/memory/__stack_pointer
  local.get $0
 )
 (func $~lib/rt/tlsf/searchBlock (param $0 i32) (param $1 i32) (result i32)
  (local $2 i32)
  local.get $1
  i32.const 256
  i32.lt_u
  if
   local.get $1
   i32.const 4
   i32.shr_u
   local.set $1
  else
   local.get $1
   i32.const 536870910
   i32.lt_u
   if
    local.get $1
    i32.const 1
    i32.const 27
    local.get $1
    i32.clz
    i32.sub
    i32.shl
    i32.add
    i32.const 1
    i32.sub
    local.set $1
   end
   local.get $1
   i32.const 31
   local.get $1
   i32.clz
   i32.sub
   local.tee $2
   i32.const 4
   i32.sub
   i32.shr_u
   i32.const 16
   i32.xor
   local.set $1
   local.get $2
   i32.const 7
   i32.sub
   local.set $2
  end
  local.get $1
  i32.const 16
  i32.lt_u
  local.get $2
  i32.const 23
  i32.lt_u
  i32.and
  i32.eqz
  if
   i32.const 0
   i32.const 1488
   i32.const 334
   i32.const 14
   call $~lib/builtins/abort
   unreachable
  end
  local.get $0
  local.get $2
  i32.const 2
  i32.shl
  i32.add
  i32.load offset=4
  i32.const -1
  local.get $1
  i32.shl
  i32.and
  local.tee $1
  if (result i32)
   local.get $0
   local.get $1
   i32.ctz
   local.get $2
   i32.const 4
   i32.shl
   i32.add
   i32.const 2
   i32.shl
   i32.add
   i32.load offset=96
  else
   local.get $0
   i32.load
   i32.const -1
   local.get $2
   i32.const 1
   i32.add
   i32.shl
   i32.and
   local.tee $1
   if (result i32)
    local.get $0
    local.get $1
    i32.ctz
    local.tee $1
    i32.const 2
    i32.shl
    i32.add
    i32.load offset=4
    local.tee $2
    i32.eqz
    if
     i32.const 0
     i32.const 1488
     i32.const 347
     i32.const 18
     call $~lib/builtins/abort
     unreachable
    end
    local.get $0
    local.get $2
    i32.ctz
    local.get $1
    i32.const 4
    i32.shl
    i32.add
    i32.const 2
    i32.shl
    i32.add
    i32.load offset=96
   else
    i32.const 0
   end
  end
 )
 (func $~lib/rt/tlsf/initialize
  (local $0 i32)
  (local $1 i32)
  memory.size
  local.tee $1
  i32.const 0
  i32.le_s
  if (result i32)
   i32.const 1
   local.get $1
   i32.sub
   memory.grow
   i32.const 0
   i32.lt_s
  else
   i32.const 0
  end
  if
   unreachable
  end
  i32.const 37856
  i32.const 0
  i32.store
  i32.const 39424
  i32.const 0
  i32.store
  loop $for-loop|0
   local.get $0
   i32.const 23
   i32.lt_u
   if
    local.get $0
    i32.const 2
    i32.shl
    i32.const 37856
    i32.add
    i32.const 0
    i32.store offset=4
    i32.const 0
    local.set $1
    loop $for-loop|1
     local.get $1
     i32.const 16
     i32.lt_u
     if
      local.get $0
      i32.const 4
      i32.shl
      local.get $1
      i32.add
      i32.const 2
      i32.shl
      i32.const 37856
      i32.add
      i32.const 0
      i32.store offset=96
      local.get $1
      i32.const 1
      i32.add
      local.set $1
      br $for-loop|1
     end
    end
    local.get $0
    i32.const 1
    i32.add
    local.set $0
    br $for-loop|0
   end
  end
  i32.const 37856
  i32.const 39428
  memory.size
  i64.extend_i32_s
  i64.const 16
  i64.shl
  call $~lib/rt/tlsf/addMemory
  i32.const 37856
  global.set $~lib/rt/tlsf/ROOT
 )
 (func $~lib/rt/tlsf/addMemory (param $0 i32) (param $1 i32) (param $2 i64)
  (local $3 i32)
  (local $4 i32)
  (local $5 i32)
  local.get $2
  local.get $1
  i64.extend_i32_u
  i64.lt_u
  if
   i32.const 0
   i32.const 1488
   i32.const 382
   i32.const 14
   call $~lib/builtins/abort
   unreachable
  end
  local.get $1
  i32.const 19
  i32.add
  i32.const -16
  i32.and
  i32.const 4
  i32.sub
  local.set $1
  local.get $0
  i32.load offset=1568
  local.tee $3
  if
   local.get $3
   i32.const 4
   i32.add
   local.get $1
   i32.gt_u
   if
    i32.const 0
    i32.const 1488
    i32.const 389
    i32.const 16
    call $~lib/builtins/abort
    unreachable
   end
   local.get $3
   local.get $1
   i32.const 16
   i32.sub
   local.tee $5
   i32.eq
   if
    local.get $3
    i32.load
    local.set $4
    local.get $5
    local.set $1
   end
  else
   local.get $0
   i32.const 1572
   i32.add
   local.get $1
   i32.gt_u
   if
    i32.const 0
    i32.const 1488
    i32.const 402
    i32.const 5
    call $~lib/builtins/abort
    unreachable
   end
  end
  local.get $2
  i32.wrap_i64
  i32.const -16
  i32.and
  local.get $1
  i32.sub
  local.tee $3
  i32.const 20
  i32.lt_u
  if
   return
  end
  local.get $1
  local.get $4
  i32.const 2
  i32.and
  local.get $3
  i32.const 8
  i32.sub
  local.tee $3
  i32.const 1
  i32.or
  i32.or
  i32.store
  local.get $1
  i32.const 0
  i32.store offset=4
  local.get $1
  i32.const 0
  i32.store offset=8
  local.get $1
  i32.const 4
  i32.add
  local.get $3
  i32.add
  local.tee $3
  i32.const 2
  i32.store
  local.get $0
  local.get $3
  i32.store offset=1568
  local.get $0
  local.get $1
  call $~lib/rt/tlsf/insertBlock
 )
 (func $~lib/rt/itcms/visitRoots
  (local $0 i32)
  (local $1 i32)
  global.get $exceptions/semantics/log
  local.tee $0
  if
   local.get $0
   call $~lib/rt/itcms/__visit
  end
  global.get $exceptions/semantics/handlers
  local.tee $0
  if
   local.get $0
   call $~lib/rt/itcms/__visit
  end
  i32.const 1392
  call $~lib/rt/itcms/__visit
  i32.const 4640
  call $~lib/rt/itcms/__visit
  i32.const 4688
  call $~lib/rt/itcms/__visit
  i32.const 1200
  call $~lib/rt/itcms/__visit
  i32.const 2192
  call $~lib/rt/itcms/__visit
  i32.const 3248
  call $~lib/rt/itcms/__visit
  global.get $~lib/rt/itcms/pinSpace
  local.tee $1
  i32.load offset=4
  i32.const -4
  i32.and
  local.set $0
  loop $while-continue|0
   local.get $0
   local.get $1
   i32.ne
   if
    local.get $0
    i32.load offset=4
    i32.const 3
    i32.and
    i32.const 3
    i32.ne
    if
     i32.const 0
     i32.const 1296
     i32.const 160
     i32.const 16
     call $~lib/builtins/abort
     unreachable
    end
    local.get $0
    i32.const 20
    i32.add
    call $~lib/rt/__visit_members
    local.get $0
    i32.load offset=4
    i32.const -4
    i32.and
    local.set $0
    br $while-continue|0
   end
  end
 )
 (func $~lib/function/Function<%28%29=>~lib/string/String>~visit (param $0 i32)
  global.get $~lib/memory/__stack_pointer
  i32.const 4
  i32.sub
  global.set $~lib/memory/__stack_pointer
  global.get $~lib/memory/__stack_pointer
  i32.const 5080
  i32.lt_s
  if
   i32.const 37872
   i32.const 37920
   i32.const 1
   i32.const 1
   call $~lib/builtins/abort
   unreachable
  end
  global.get $~lib/memory/__stack_pointer
  i32.const 0
  i32.store
  global.get $~lib/memory/__stack_pointer
  local.get $0
  i32.store
  local.get $0
  i32.load offset=4
  call $~lib/rt/itcms/__visit
  global.get $~lib/memory/__stack_pointer
  i32.const 4
  i32.add
  global.set $~lib/memory/__stack_pointer
 )
 (func $~lib/error/RangeError#constructor (param $0 i32) (result i32)
  (local $1 i32)
  global.get $~lib/memory/__stack_pointer
  i32.const 12
  i32.sub
  global.set $~lib/memory/__stack_pointer
  global.get $~lib/memory/__stack_pointer
  i32.const 5080
  i32.lt_s
  if
   i32.const 37872
   i32.const 37920
   i32.const 1
   i32.const 1
   call $~lib/builtins/abort
   unreachable
  end
  global.get $~lib/memory/__stack_pointer
  i64.const 0
  i64.store
  global.get $~lib/memory/__stack_pointer
  i32.const 0
  i32.store offset=8
  global.get $~lib/memory/__stack_pointer
  i32.const 12
  i32.const 6
  call $~lib/rt/itcms/__new
  local.tee $1
  i32.store
  global.get $~lib/memory/__stack_pointer
  local.get $1
  i32.store offset=4
  global.get $~lib/memory/__stack_pointer
  local.get $0
  i32.store offset=8
  global.get $~lib/memory/__stack_pointer
  local.get $1
  local.get $0
  call $~lib/error/Error#constructor
  local.tee $0
  i32.store
  global.get $~lib/memory/__stack_pointer
  local.get $0
  i32.store offset=4
  local.get $0
  i32.const 1584
  i32.store
  local.get $0
  i32.const 1584
  i32.const 0
  call $~lib/rt/itcms/__link
  global.get $~lib/memory/__stack_pointer
  i32.const 12
  i32.add
  global.set $~lib/memory/__stack_pointer
  local.get $0
 )
 (func $exceptions/semantics/test_void_return
  (local $0 i32)
  (local $1 i32)
  (local $2 i32)
  (local $3 i32)
  global.get $~lib/memory/__stack_pointer
  local.set $2
  try $~exception-guard
   global.get $~lib/memory/__stack_pointer
   i32.const 4
   i32.sub
   global.set $~lib/memory/__stack_pointer
   global.get $~lib/memory/__stack_pointer
   i32.const 5080
   i32.lt_s
   if
    i32.const 37872
    i32.const 37920
    i32.const 1
    i32.const 1
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i32.const 0
   i32.store
   i32.const 1056
   global.set $exceptions/semantics/log
   global.get $~lib/memory/__stack_pointer
   i32.const 8
   i32.sub
   global.set $~lib/memory/__stack_pointer
   global.get $~lib/memory/__stack_pointer
   i32.const 5080
   i32.lt_s
   if
    i32.const 37872
    i32.const 37920
    i32.const 1
    i32.const 1
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i64.const 0
   i64.store
   global.get $~lib/memory/__stack_pointer
   local.set $0
   block $finally|0
    try $try|0
     i32.const 1
     call $exceptions/semantics/churn
     i32.const 1
     local.set $0
     br $finally|0
    catch $~lib/error
     
     local.set $1
     local.get $0
     global.set $~lib/memory/__stack_pointer
     global.get $~lib/memory/__stack_pointer
     local.get $1
     i32.store
     i32.const 2
     local.set $0
    catch_all
     local.get $0
     global.set $~lib/memory/__stack_pointer
     global.get $~lib/memory/__stack_pointer
     global.get $exceptions/semantics/log
     local.tee $0
     i32.store offset=4
     local.get $0
     i32.const 4912
     call $~lib/string/String.__concat
     global.set $exceptions/semantics/log
     rethrow $try|0
    end
   end
   global.get $~lib/memory/__stack_pointer
   global.get $exceptions/semantics/log
   local.tee $3
   i32.store offset=4
   local.get $3
   i32.const 4912
   call $~lib/string/String.__concat
   global.set $exceptions/semantics/log
   block $__inlined_func$exceptions/semantics/voidRet$228
    local.get $0
    i32.const 1
    i32.eq
    if
     global.get $~lib/memory/__stack_pointer
     i32.const 8
     i32.add
     global.set $~lib/memory/__stack_pointer
     br $__inlined_func$exceptions/semantics/voidRet$228
    end
    local.get $0
    i32.const 2
    i32.eq
    if
     local.get $1
     throw $~lib/error
    end
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   global.get $exceptions/semantics/log
   local.tee $0
   i32.store
   local.get $0
   i32.const 4912
   call $~lib/string/String.__eq
   i32.eqz
   if
    i32.const 0
    i32.const 3408
    i32.const 204
    i32.const 3
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i32.const 4
   i32.add
   global.set $~lib/memory/__stack_pointer
  catch_all
   local.get $2
   global.set $~lib/memory/__stack_pointer
   rethrow $~exception-guard
  end
 )
 (func $exceptions/semantics/test_this
  (local $0 i32)
  (local $1 i32)
  (local $2 i32)
  (local $3 i32)
  (local $4 i32)
  global.get $~lib/memory/__stack_pointer
  local.set $1
  try $~exception-guard
   global.get $~lib/memory/__stack_pointer
   i32.const 8
   i32.sub
   global.set $~lib/memory/__stack_pointer
   global.get $~lib/memory/__stack_pointer
   i32.const 5080
   i32.lt_s
   if
    i32.const 37872
    i32.const 37920
    i32.const 1
    i32.const 1
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i64.const 0
   i64.store
   global.get $~lib/memory/__stack_pointer
   global.get $~lib/memory/__stack_pointer
   i32.const 12
   i32.sub
   global.set $~lib/memory/__stack_pointer
   global.get $~lib/memory/__stack_pointer
   i32.const 5080
   i32.lt_s
   if
    i32.const 37872
    i32.const 37920
    i32.const 1
    i32.const 1
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i64.const 0
   i64.store
   global.get $~lib/memory/__stack_pointer
   i32.const 0
   i32.store offset=8
   global.get $~lib/memory/__stack_pointer
   i32.const 4
   i32.const 12
   call $~lib/rt/itcms/__new
   local.tee $0
   i32.store
   global.get $~lib/memory/__stack_pointer
   local.get $0
   i32.store offset=4
   local.get $0
   i32.const 0
   i32.store
   global.get $~lib/memory/__stack_pointer
   local.set $2
   try
    i32.const 5008
    call $exceptions/semantics/thrower
   catch $~lib/error
    
    local.set $3
    local.get $2
    global.set $~lib/memory/__stack_pointer
    global.get $~lib/memory/__stack_pointer
    local.get $3
    i32.store offset=8
    global.get $~lib/memory/__stack_pointer
    local.get $0
    i32.store offset=4
    local.get $0
    i32.const 5
    i32.store
   end
   global.get $~lib/memory/__stack_pointer
   i32.const 12
   i32.add
   global.set $~lib/memory/__stack_pointer
   local.get $0
   i32.store
   global.get $~lib/memory/__stack_pointer
   local.get $0
   i32.store offset=4
   local.get $0
   i32.load
   i32.const 5
   i32.ne
   if
    i32.const 0
    i32.const 3408
    i32.const 192
    i32.const 3
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   local.get $0
   i32.store offset=4
   global.get $~lib/memory/__stack_pointer
   i32.const 12
   i32.sub
   global.set $~lib/memory/__stack_pointer
   global.get $~lib/memory/__stack_pointer
   i32.const 5080
   i32.lt_s
   if
    i32.const 37872
    i32.const 37920
    i32.const 1
    i32.const 1
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i64.const 0
   i64.store
   global.get $~lib/memory/__stack_pointer
   i32.const 0
   i32.store offset=8
   global.get $~lib/memory/__stack_pointer
   local.get $0
   i32.store
   local.get $0
   i32.load
   global.get $~lib/memory/__stack_pointer
   local.get $0
   i32.store
   global.get $~lib/memory/__stack_pointer
   local.get $0
   i32.store offset=8
   local.get $0
   local.get $0
   i32.load
   i32.const 1
   i32.add
   i32.store
   global.get $~lib/memory/__stack_pointer
   i32.const 12
   i32.add
   global.set $~lib/memory/__stack_pointer
   i32.const 5
   i32.ne
   if
    i32.const 0
    i32.const 3408
    i32.const 193
    i32.const 3
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   local.get $0
   i32.store offset=4
   local.get $0
   i32.load
   i32.const 6
   i32.ne
   if
    i32.const 0
    i32.const 3408
    i32.const 194
    i32.const 3
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i32.const 8
   i32.add
   global.set $~lib/memory/__stack_pointer
  catch_all
   local.get $1
   global.set $~lib/memory/__stack_pointer
   rethrow $~exception-guard
  end
 )
 (func $exceptions/semantics/test_switch_in_try
  (local $0 i32)
  (local $1 i32)
  (local $2 i32)
  (local $3 i32)
  (local $4 i32)
  (local $5 i32)
  global.get $~lib/memory/__stack_pointer
  local.set $3
  try $~exception-guard
   global.get $~lib/memory/__stack_pointer
   i32.const 8
   i32.sub
   global.set $~lib/memory/__stack_pointer
   global.get $~lib/memory/__stack_pointer
   i32.const 5080
   i32.lt_s
   if
    i32.const 37872
    i32.const 37920
    i32.const 1
    i32.const 1
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i64.const 0
   i64.store
   i32.const 1056
   global.set $exceptions/semantics/log
   loop $for-loop|0
    local.get $2
    i32.const 2
    i32.lt_s
    if
     global.get $~lib/memory/__stack_pointer
     local.set $4
     i32.const 0
     local.set $0
     block $finally|1
      try $try|1
       block $break|2
        local.get $2
        i32.eqz
        if
         global.get $~lib/memory/__stack_pointer
         global.get $exceptions/semantics/log
         local.tee $5
         i32.store
         local.get $5
         i32.const 4432
         call $~lib/string/String.__concat
         global.set $exceptions/semantics/log
         br $break|2
        end
        global.get $~lib/memory/__stack_pointer
        global.get $exceptions/semantics/log
        local.tee $0
        i32.store
        local.get $0
        i32.const 4464
        call $~lib/string/String.__concat
        global.set $exceptions/semantics/log
        i32.const 3
        local.set $0
        br $finally|1
       end
       global.get $~lib/memory/__stack_pointer
       global.get $exceptions/semantics/log
       local.tee $5
       i32.store
       local.get $5
       i32.const 4496
       call $~lib/string/String.__concat
       global.set $exceptions/semantics/log
      catch $~lib/error
       
       local.set $1
       local.get $4
       global.set $~lib/memory/__stack_pointer
       global.get $~lib/memory/__stack_pointer
       local.get $1
       i32.store offset=4
       i32.const 2
       local.set $0
      catch_all
       local.get $4
       global.set $~lib/memory/__stack_pointer
       global.get $~lib/memory/__stack_pointer
       global.get $exceptions/semantics/log
       local.tee $0
       i32.store
       local.get $0
       i32.const 3616
       call $~lib/string/String.__concat
       global.set $exceptions/semantics/log
       rethrow $try|1
      end
     end
     global.get $~lib/memory/__stack_pointer
     global.get $exceptions/semantics/log
     local.tee $4
     i32.store
     local.get $4
     i32.const 3616
     call $~lib/string/String.__concat
     global.set $exceptions/semantics/log
     local.get $0
     i32.const 2
     i32.eq
     if
      local.get $1
      throw $~lib/error
     end
     block $for-continue|0
      local.get $0
      i32.const 3
      i32.eq
      br_if $for-continue|0
     end
     local.get $2
     i32.const 1
     i32.add
     local.set $2
     br $for-loop|0
    end
   end
   global.get $~lib/memory/__stack_pointer
   global.get $exceptions/semantics/log
   local.tee $0
   i32.store
   local.get $0
   i32.const 4528
   call $~lib/string/String.__eq
   i32.eqz
   if
    i32.const 0
    i32.const 3408
    i32.const 132
    i32.const 3
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i32.const 8
   i32.add
   global.set $~lib/memory/__stack_pointer
  catch_all
   local.get $3
   global.set $~lib/memory/__stack_pointer
   rethrow $~exception-guard
  end
 )
 (func $exceptions/semantics/test_rethrow
  (local $0 i32)
  (local $1 i32)
  (local $2 i32)
  (local $3 i32)
  global.get $~lib/memory/__stack_pointer
  local.set $1
  try $~exception-guard
   global.get $~lib/memory/__stack_pointer
   i32.const 32
   i32.sub
   global.set $~lib/memory/__stack_pointer
   global.get $~lib/memory/__stack_pointer
   i32.const 5080
   i32.lt_s
   if
    i32.const 37872
    i32.const 37920
    i32.const 1
    i32.const 1
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i32.const 0
   i32.const 32
   memory.fill
   i32.const 1056
   local.set $0
   global.get $~lib/memory/__stack_pointer
   i32.const 1056
   i32.store
   global.get $~lib/memory/__stack_pointer
   local.set $2
   try
    global.get $~lib/memory/__stack_pointer
    local.set $3
    try
     i32.const 4240
     call $exceptions/semantics/thrower
    catch $~lib/error
     
     local.set $0
     local.get $3
     global.set $~lib/memory/__stack_pointer
     global.get $~lib/memory/__stack_pointer
     local.get $0
     i32.store offset=4
     global.get $~lib/memory/__stack_pointer
     local.get $0
     i32.store offset=16
     global.get $~lib/memory/__stack_pointer
     local.get $0
     i32.load offset=8
     local.tee $0
     i32.store offset=12
     local.get $0
     i32.const 4272
     call $~lib/string/String.__concat
     local.set $0
     global.get $~lib/memory/__stack_pointer
     local.get $0
     i32.store offset=8
     i32.const 0
     local.get $0
     call $~lib/error/Error#constructor
     throw $~lib/error
    end
   catch $~lib/error
    
    local.set $0
    local.get $2
    global.set $~lib/memory/__stack_pointer
    global.get $~lib/memory/__stack_pointer
    local.get $0
    i32.store offset=20
    global.get $~lib/memory/__stack_pointer
    local.get $0
    i32.store offset=8
    global.get $~lib/memory/__stack_pointer
    local.get $0
    i32.load offset=8
    local.tee $0
    i32.store
   end
   global.get $~lib/memory/__stack_pointer
   local.get $0
   i32.store offset=8
   local.get $0
   i32.const 4304
   call $~lib/string/String.__eq
   i32.eqz
   if
    i32.const 0
    i32.const 3408
    i32.const 112
    i32.const 3
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i32.const 1056
   i32.store
   global.get $~lib/memory/__stack_pointer
   local.set $0
   try
    global.get $~lib/memory/__stack_pointer
    local.set $2
    try
     i32.const 4352
     call $exceptions/semantics/thrower
    catch $~lib/error
     
     local.set $3
     local.get $2
     global.set $~lib/memory/__stack_pointer
     global.get $~lib/memory/__stack_pointer
     local.get $3
     i32.store offset=24
    catch_all
     local.get $2
     global.set $~lib/memory/__stack_pointer
     i32.const 0
     i32.const 4384
     call $~lib/error/Error#constructor
     throw $~lib/error
    end
    i32.const 0
    i32.const 4384
    call $~lib/error/Error#constructor
    throw $~lib/error
   catch $~lib/error
    
    local.set $2
    local.get $0
    global.set $~lib/memory/__stack_pointer
    global.get $~lib/memory/__stack_pointer
    local.get $2
    i32.store offset=28
    global.get $~lib/memory/__stack_pointer
    local.get $2
    i32.store offset=8
    global.get $~lib/memory/__stack_pointer
    local.get $2
    i32.load offset=8
    local.tee $0
    i32.store
   end
   global.get $~lib/memory/__stack_pointer
   local.get $0
   i32.store offset=8
   local.get $0
   i32.const 4384
   call $~lib/string/String.__eq
   i32.eqz
   if
    i32.const 0
    i32.const 3408
    i32.const 117
    i32.const 3
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i32.const 32
   i32.add
   global.set $~lib/memory/__stack_pointer
  catch_all
   local.get $1
   global.set $~lib/memory/__stack_pointer
   rethrow $~exception-guard
  end
 )
 (func $exceptions/semantics/test_nested_finally
  (local $0 i32)
  (local $1 i32)
  (local $2 i32)
  (local $3 i32)
  (local $4 i32)
  global.get $~lib/memory/__stack_pointer
  local.set $3
  try $~exception-guard
   global.get $~lib/memory/__stack_pointer
   i32.const 4
   i32.sub
   global.set $~lib/memory/__stack_pointer
   global.get $~lib/memory/__stack_pointer
   i32.const 5080
   i32.lt_s
   if
    i32.const 37872
    i32.const 37920
    i32.const 1
    i32.const 1
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i32.const 0
   i32.store
   i32.const 1056
   global.set $exceptions/semantics/log
   global.get $~lib/memory/__stack_pointer
   i32.const 12
   i32.sub
   global.set $~lib/memory/__stack_pointer
   global.get $~lib/memory/__stack_pointer
   i32.const 5080
   i32.lt_s
   if
    i32.const 37872
    i32.const 37920
    i32.const 1
    i32.const 1
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i64.const 0
   i64.store
   global.get $~lib/memory/__stack_pointer
   i32.const 0
   i32.store offset=8
   global.get $~lib/memory/__stack_pointer
   local.set $1
   block $finally|0
    try $try|0
     global.get $~lib/memory/__stack_pointer
     global.get $exceptions/semantics/log
     local.tee $4
     i32.store offset=4
     local.get $4
     i32.const 4080
     call $~lib/string/String.__concat
     global.set $exceptions/semantics/log
     i32.const 7
     local.set $2
     i32.const 1
     local.set $1
     br $finally|0
    catch $~lib/error
     
     local.set $0
     local.get $1
     global.set $~lib/memory/__stack_pointer
     global.get $~lib/memory/__stack_pointer
     local.get $0
     i32.store offset=8
     i32.const 2
     local.set $1
    catch_all
     local.get $1
     global.set $~lib/memory/__stack_pointer
     global.get $~lib/memory/__stack_pointer
     global.get $exceptions/semantics/log
     local.tee $0
     i32.store offset=4
     local.get $0
     i32.const 4112
     call $~lib/string/String.__concat
     global.set $exceptions/semantics/log
     rethrow $try|0
    end
   end
   global.get $~lib/memory/__stack_pointer
   global.get $exceptions/semantics/log
   local.tee $4
   i32.store offset=4
   local.get $4
   i32.const 4112
   call $~lib/string/String.__concat
   global.set $exceptions/semantics/log
   block $__inlined_func$exceptions/semantics/nested$220
    local.get $1
    i32.const 1
    i32.eq
    if
     global.get $~lib/memory/__stack_pointer
     i32.const 12
     i32.add
     global.set $~lib/memory/__stack_pointer
     br $__inlined_func$exceptions/semantics/nested$220
    end
    local.get $1
    i32.const 2
    i32.eq
    if
     local.get $0
     throw $~lib/error
    end
    unreachable
   end
   local.get $2
   i32.const 7
   i32.ne
   if
    i32.const 0
    i32.const 3408
    i32.const 99
    i32.const 3
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   global.get $exceptions/semantics/log
   local.tee $0
   i32.store
   local.get $0
   i32.const 4144
   call $~lib/string/String.__eq
   i32.eqz
   if
    i32.const 0
    i32.const 3408
    i32.const 100
    i32.const 3
    call $~lib/builtins/abort
    unreachable
   end
   i32.const 1056
   global.set $exceptions/semantics/log
   i32.const 0
   local.set $0
   global.get $~lib/memory/__stack_pointer
   i32.const 12
   i32.sub
   global.set $~lib/memory/__stack_pointer
   global.get $~lib/memory/__stack_pointer
   i32.const 5080
   i32.lt_s
   if
    i32.const 37872
    i32.const 37920
    i32.const 1
    i32.const 1
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i64.const 0
   i64.store
   global.get $~lib/memory/__stack_pointer
   i32.const 0
   i32.store offset=8
   i32.const 0
   local.set $2
   loop $while-continue|0
    global.get $~lib/memory/__stack_pointer
    local.set $1
    block $finally|10
     try $try|11
      local.get $2
      i32.const 1
      i32.add
      local.set $2
      global.get $~lib/memory/__stack_pointer
      global.get $exceptions/semantics/log
      local.tee $4
      i32.store offset=4
      local.get $4
      i32.const 3680
      call $~lib/string/String.__concat
      global.set $exceptions/semantics/log
      i32.const 3
      local.set $1
      br $finally|10
     catch $~lib/error
      
      local.set $0
      local.get $1
      global.set $~lib/memory/__stack_pointer
      global.get $~lib/memory/__stack_pointer
      local.get $0
      i32.store offset=8
      i32.const 2
      local.set $1
     catch_all
      local.get $1
      global.set $~lib/memory/__stack_pointer
      global.get $~lib/memory/__stack_pointer
      global.get $exceptions/semantics/log
      local.tee $0
      i32.store offset=4
      local.get $0
      i32.const 4176
      call $~lib/string/String.__concat
      global.set $exceptions/semantics/log
      rethrow $try|11
     end
    end
    global.get $~lib/memory/__stack_pointer
    global.get $exceptions/semantics/log
    local.tee $4
    i32.store offset=4
    local.get $4
    i32.const 4176
    call $~lib/string/String.__concat
    global.set $exceptions/semantics/log
    local.get $1
    i32.const 2
    i32.eq
    if
     local.get $0
     throw $~lib/error
    end
    local.get $1
    i32.const 3
    i32.ne
    br_if $while-continue|0
   end
   global.get $~lib/memory/__stack_pointer
   i32.const 12
   i32.add
   global.set $~lib/memory/__stack_pointer
   local.get $2
   i32.const 1
   i32.ne
   if
    i32.const 0
    i32.const 3408
    i32.const 102
    i32.const 3
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   global.get $exceptions/semantics/log
   local.tee $0
   i32.store
   local.get $0
   i32.const 4208
   call $~lib/string/String.__eq
   i32.eqz
   if
    i32.const 0
    i32.const 3408
    i32.const 103
    i32.const 3
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i32.const 4
   i32.add
   global.set $~lib/memory/__stack_pointer
  catch_all
   local.get $3
   global.set $~lib/memory/__stack_pointer
   rethrow $~exception-guard
  end
 )
 (func $exceptions/semantics/test_many_finally_cycles
  (local $0 i32)
  (local $1 i32)
  (local $2 i32)
  (local $3 i32)
  (local $4 i32)
  (local $5 i32)
  (local $6 i32)
  global.get $~lib/memory/__stack_pointer
  local.set $4
  try $~exception-guard
   global.get $~lib/memory/__stack_pointer
   i32.const 4
   i32.sub
   global.set $~lib/memory/__stack_pointer
   global.get $~lib/memory/__stack_pointer
   i32.const 5080
   i32.lt_s
   if
    i32.const 37872
    i32.const 37920
    i32.const 1
    i32.const 1
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i32.const 0
   i32.store
   loop $for-loop|0
    local.get $2
    i32.const 100000
    i32.lt_s
    if
     global.get $~lib/memory/__stack_pointer
     local.set $5
     try
      block $__inlined_func$exceptions/semantics/withFinally$82
       i32.const 0
       local.set $1
       global.get $~lib/memory/__stack_pointer
       i32.const 20
       i32.sub
       global.set $~lib/memory/__stack_pointer
       global.get $~lib/memory/__stack_pointer
       i32.const 5080
       i32.lt_s
       if
        i32.const 37872
        i32.const 37920
        i32.const 1
        i32.const 1
        call $~lib/builtins/abort
        unreachable
       end
       global.get $~lib/memory/__stack_pointer
       i32.const 0
       i32.const 20
       memory.fill
       global.get $~lib/memory/__stack_pointer
       local.get $2
       call $~lib/number/I32#toString
       local.set $6
       global.get $~lib/memory/__stack_pointer
       local.get $6
       i32.store
       i32.const 4912
       local.get $6
       call $~lib/string/String.__concat
       local.tee $6
       i32.store offset=4
       global.get $~lib/memory/__stack_pointer
       local.set $0
       block $finally|0
        try $try|0
         local.get $2
         i32.const 1
         i32.and
         if
          global.get $~lib/memory/__stack_pointer
          local.get $6
          i32.store
          local.get $6
          call $exceptions/semantics/thrower
         end
         global.get $~lib/memory/__stack_pointer
         local.get $6
         i32.store
         local.get $6
         i32.const 20
         i32.sub
         i32.load offset=16
         drop
         i32.const 1
         local.set $0
         br $finally|0
        catch $~lib/error
         
         local.set $1
         local.get $0
         global.set $~lib/memory/__stack_pointer
         global.get $~lib/memory/__stack_pointer
         local.get $1
         i32.store offset=8
         i32.const 2
         local.set $0
        catch_all
         local.get $0
         global.set $~lib/memory/__stack_pointer
         global.get $~lib/memory/__stack_pointer
         local.get $6
         i32.store
         global.get $~lib/memory/__stack_pointer
         local.get $6
         i32.const 4944
         call $~lib/string/String.__concat
         i32.store offset=12
         rethrow $try|0
        end
       end
       global.get $~lib/memory/__stack_pointer
       local.get $6
       i32.store
       global.get $~lib/memory/__stack_pointer
       local.get $6
       i32.const 4944
       call $~lib/string/String.__concat
       i32.store offset=16
       local.get $0
       i32.const 1
       i32.eq
       if
        global.get $~lib/memory/__stack_pointer
        i32.const 20
        i32.add
        global.set $~lib/memory/__stack_pointer
        br $__inlined_func$exceptions/semantics/withFinally$82
       end
       local.get $0
       i32.const 2
       i32.eq
       if
        local.get $1
        throw $~lib/error
       end
       unreachable
      end
     catch $~lib/error
      
      local.set $0
      local.get $5
      global.set $~lib/memory/__stack_pointer
      global.get $~lib/memory/__stack_pointer
      local.get $0
      i32.store
      local.get $3
      i32.const 1
      i32.add
      local.set $3
     end
     local.get $2
     i32.const 1
     i32.add
     local.set $2
     br $for-loop|0
    end
   end
   local.get $3
   i32.const 50000
   i32.ne
   if
    i32.const 0
    i32.const 3408
    i32.const 167
    i32.const 3
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i32.const 4
   i32.add
   global.set $~lib/memory/__stack_pointer
  catch_all
   local.get $4
   global.set $~lib/memory/__stack_pointer
   rethrow $~exception-guard
  end
 )
 (func $exceptions/semantics/test_flow_after
  (local $0 i32)
  (local $1 i32)
  (local $2 i32)
  global.get $~lib/memory/__stack_pointer
  local.set $1
  try $~exception-guard
   global.get $~lib/memory/__stack_pointer
   i32.const 16
   i32.sub
   global.set $~lib/memory/__stack_pointer
   global.get $~lib/memory/__stack_pointer
   i32.const 5080
   i32.lt_s
   if
    i32.const 37872
    i32.const 37920
    i32.const 1
    i32.const 1
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i64.const 0
   i64.store
   global.get $~lib/memory/__stack_pointer
   i64.const 0
   i64.store offset=8
   global.get $~lib/memory/__stack_pointer
   local.set $2
   try
    i32.const 3680
    local.set $0
    global.get $~lib/memory/__stack_pointer
    i32.const 3680
    i32.store offset=4
    i32.const 4976
    call $exceptions/semantics/thrower
   catch $~lib/error
    
    local.set $0
    local.get $2
    global.set $~lib/memory/__stack_pointer
    global.get $~lib/memory/__stack_pointer
    local.get $0
    i32.store offset=8
    i32.const 4176
    local.set $0
    global.get $~lib/memory/__stack_pointer
    i32.const 4176
    i32.store offset=4
   end
   global.get $~lib/memory/__stack_pointer
   local.get $0
   i32.store offset=12
   local.get $0
   i32.const 4176
   call $~lib/string/String.__eq
   i32.eqz
   if
    i32.const 0
    i32.const 3408
    i32.const 177
    i32.const 3
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i32.const 16
   i32.add
   global.set $~lib/memory/__stack_pointer
  catch_all
   local.get $1
   global.set $~lib/memory/__stack_pointer
   rethrow $~exception-guard
  end
 )
 (func $exceptions/semantics/test_finally_uncaught
  (local $0 i32)
  (local $1 i32)
  (local $2 i32)
  (local $3 i32)
  (local $4 i32)
  (local $5 i32)
  (local $6 i32)
  global.get $~lib/memory/__stack_pointer
  local.set $2
  try $~exception-guard
   global.get $~lib/memory/__stack_pointer
   i32.const 12
   i32.sub
   global.set $~lib/memory/__stack_pointer
   global.get $~lib/memory/__stack_pointer
   i32.const 5080
   i32.lt_s
   if
    i32.const 37872
    i32.const 37920
    i32.const 1
    i32.const 1
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i64.const 0
   i64.store
   global.get $~lib/memory/__stack_pointer
   i32.const 0
   i32.store offset=8
   i32.const 1056
   global.set $exceptions/semantics/log
   i32.const 1056
   local.set $1
   global.get $~lib/memory/__stack_pointer
   i32.const 1056
   i32.store
   global.get $~lib/memory/__stack_pointer
   local.set $3
   try
    global.get $~lib/memory/__stack_pointer
    i32.const 8
    i32.sub
    global.set $~lib/memory/__stack_pointer
    global.get $~lib/memory/__stack_pointer
    i32.const 5080
    i32.lt_s
    if
     i32.const 37872
     i32.const 37920
     i32.const 1
     i32.const 1
     call $~lib/builtins/abort
     unreachable
    end
    global.get $~lib/memory/__stack_pointer
    i64.const 0
    i64.store
    global.get $~lib/memory/__stack_pointer
    local.set $5
    try $try|0
     global.get $~lib/memory/__stack_pointer
     global.get $exceptions/semantics/log
     local.tee $6
     i32.store
     local.get $6
     i32.const 3856
     call $~lib/string/String.__concat
     global.set $exceptions/semantics/log
     i32.const 3888
     call $exceptions/semantics/thrower
     global.get $~lib/memory/__stack_pointer
     global.get $exceptions/semantics/log
     local.tee $6
     i32.store
     local.get $6
     i32.const 3920
     call $~lib/string/String.__concat
     global.set $exceptions/semantics/log
    catch $~lib/error
     
     local.set $0
     local.get $5
     global.set $~lib/memory/__stack_pointer
     global.get $~lib/memory/__stack_pointer
     local.get $0
     i32.store offset=4
     i32.const 2
     local.set $4
    catch_all
     local.get $5
     global.set $~lib/memory/__stack_pointer
     global.get $~lib/memory/__stack_pointer
     global.get $exceptions/semantics/log
     local.tee $0
     i32.store
     local.get $0
     i32.const 3616
     call $~lib/string/String.__concat
     global.set $exceptions/semantics/log
     rethrow $try|0
    end
    global.get $~lib/memory/__stack_pointer
    global.get $exceptions/semantics/log
    local.tee $5
    i32.store
    local.get $5
    i32.const 3616
    call $~lib/string/String.__concat
    global.set $exceptions/semantics/log
    local.get $4
    i32.const 2
    i32.eq
    if
     local.get $0
     throw $~lib/error
    end
    global.get $~lib/memory/__stack_pointer
    i32.const 8
    i32.add
    global.set $~lib/memory/__stack_pointer
   catch $~lib/error
    
    local.set $0
    local.get $3
    global.set $~lib/memory/__stack_pointer
    global.get $~lib/memory/__stack_pointer
    local.get $0
    i32.store offset=4
    global.get $~lib/memory/__stack_pointer
    local.get $0
    i32.store offset=8
    global.get $~lib/memory/__stack_pointer
    local.get $0
    i32.load offset=8
    local.tee $1
    i32.store
   end
   global.get $~lib/memory/__stack_pointer
   local.get $1
   i32.store offset=8
   local.get $1
   i32.const 3888
   call $~lib/string/String.__eq
   i32.eqz
   if
    i32.const 0
    i32.const 3408
    i32.const 53
    i32.const 3
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   global.get $exceptions/semantics/log
   local.tee $0
   i32.store offset=8
   local.get $0
   i32.const 3952
   call $~lib/string/String.__eq
   i32.eqz
   if
    i32.const 0
    i32.const 3408
    i32.const 54
    i32.const 3
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i32.const 12
   i32.add
   global.set $~lib/memory/__stack_pointer
  catch_all
   local.get $2
   global.set $~lib/memory/__stack_pointer
   rethrow $~exception-guard
  end
 )
 (func $exceptions/semantics/test_finally_return
  (local $0 i32)
  (local $1 i32)
  (local $2 i32)
  (local $3 i32)
  (local $4 i32)
  global.get $~lib/memory/__stack_pointer
  local.set $3
  try $~exception-guard
   global.get $~lib/memory/__stack_pointer
   i32.const 4
   i32.sub
   global.set $~lib/memory/__stack_pointer
   global.get $~lib/memory/__stack_pointer
   i32.const 5080
   i32.lt_s
   if
    i32.const 37872
    i32.const 37920
    i32.const 1
    i32.const 1
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i32.const 0
   i32.store
   i32.const 1056
   global.set $exceptions/semantics/log
   global.get $~lib/memory/__stack_pointer
   i32.const 8
   i32.sub
   global.set $~lib/memory/__stack_pointer
   global.get $~lib/memory/__stack_pointer
   i32.const 5080
   i32.lt_s
   if
    i32.const 37872
    i32.const 37920
    i32.const 1
    i32.const 1
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i64.const 0
   i64.store
   global.get $~lib/memory/__stack_pointer
   local.set $0
   block $finally|0
    try $try|0
     global.get $~lib/memory/__stack_pointer
     global.get $exceptions/semantics/log
     local.tee $4
     i32.store
     local.get $4
     i32.const 3584
     call $~lib/string/String.__concat
     global.set $exceptions/semantics/log
     i32.const 1
     local.set $1
     i32.const 1
     local.set $0
     br $finally|0
    catch $~lib/error
     
     local.set $2
     local.get $0
     global.set $~lib/memory/__stack_pointer
     global.get $~lib/memory/__stack_pointer
     local.get $2
     i32.store offset=4
     i32.const 2
     local.set $0
    catch_all
     local.get $0
     global.set $~lib/memory/__stack_pointer
     global.get $~lib/memory/__stack_pointer
     global.get $exceptions/semantics/log
     local.tee $0
     i32.store
     local.get $0
     i32.const 3616
     call $~lib/string/String.__concat
     global.set $exceptions/semantics/log
     rethrow $try|0
    end
   end
   global.get $~lib/memory/__stack_pointer
   global.get $exceptions/semantics/log
   local.tee $4
   i32.store
   local.get $4
   i32.const 3616
   call $~lib/string/String.__concat
   global.set $exceptions/semantics/log
   block $__inlined_func$exceptions/semantics/retFinally$216
    local.get $0
    i32.const 1
    i32.eq
    if
     global.get $~lib/memory/__stack_pointer
     i32.const 8
     i32.add
     global.set $~lib/memory/__stack_pointer
     br $__inlined_func$exceptions/semantics/retFinally$216
    end
    local.get $0
    i32.const 2
    i32.eq
    if
     local.get $2
     throw $~lib/error
    end
    unreachable
   end
   local.get $1
   i32.const 1
   i32.ne
   if
    i32.const 0
    i32.const 3408
    i32.const 37
    i32.const 3
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   global.get $exceptions/semantics/log
   local.tee $0
   i32.store
   local.get $0
   i32.const 3648
   call $~lib/string/String.__eq
   i32.eqz
   if
    i32.const 0
    i32.const 3408
    i32.const 38
    i32.const 3
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i32.const 4
   i32.sub
   global.set $~lib/memory/__stack_pointer
   global.get $~lib/memory/__stack_pointer
   i32.const 5080
   i32.lt_s
   if
    i32.const 37872
    i32.const 37920
    i32.const 1
    i32.const 1
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i32.const 0
   i32.store
   global.get $~lib/memory/__stack_pointer
   i32.const 4
   i32.add
   global.set $~lib/memory/__stack_pointer
   i32.const 1056
   global.set $exceptions/semantics/log
   i32.const 0
   local.set $1
   i32.const 0
   local.set $2
   global.get $~lib/memory/__stack_pointer
   i32.const 20
   i32.sub
   global.set $~lib/memory/__stack_pointer
   global.get $~lib/memory/__stack_pointer
   i32.const 5080
   i32.lt_s
   if
    i32.const 37872
    i32.const 37920
    i32.const 1
    i32.const 1
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i32.const 0
   i32.const 20
   memory.fill
   global.get $~lib/memory/__stack_pointer
   local.set $0
   block $finally|02
    try $try|03
     try
      i32.const 3680
      call $exceptions/semantics/thrower
      i32.const 3344
      local.set $1
      global.get $~lib/memory/__stack_pointer
      i32.const 3344
      i32.store
      i32.const 1
      local.set $0
      br $finally|02
     catch $~lib/error
      
      local.set $4
      local.get $0
      global.set $~lib/memory/__stack_pointer
      global.get $~lib/memory/__stack_pointer
      local.get $4
      i32.store offset=4
      global.get $~lib/memory/__stack_pointer
      local.get $4
      i32.store offset=12
      global.get $~lib/memory/__stack_pointer
      local.get $4
      i32.load offset=8
      local.tee $4
      i32.store offset=8
      global.get $~lib/memory/__stack_pointer
      i32.const 3712
      local.get $4
      call $~lib/string/String.__concat
      local.tee $1
      i32.store
      i32.const 1
      local.set $0
      br $finally|02
     end
     unreachable
    catch $~lib/error
     
     local.set $2
     local.get $0
     global.set $~lib/memory/__stack_pointer
     global.get $~lib/memory/__stack_pointer
     local.get $2
     i32.store offset=16
     i32.const 2
     local.set $0
    catch_all
     local.get $0
     global.set $~lib/memory/__stack_pointer
     global.get $~lib/memory/__stack_pointer
     global.get $exceptions/semantics/log
     local.tee $0
     i32.store offset=8
     local.get $0
     i32.const 3744
     call $~lib/string/String.__concat
     global.set $exceptions/semantics/log
     i32.const 20000
     call $exceptions/semantics/churn
     call $~lib/rt/itcms/__collect
     rethrow $try|03
    end
   end
   global.get $~lib/memory/__stack_pointer
   global.get $exceptions/semantics/log
   local.tee $4
   i32.store offset=8
   local.get $4
   i32.const 3744
   call $~lib/string/String.__concat
   global.set $exceptions/semantics/log
   i32.const 20000
   call $exceptions/semantics/churn
   call $~lib/rt/itcms/__collect
   block $__inlined_func$exceptions/semantics/retFromCatch$218
    local.get $0
    i32.const 1
    i32.eq
    if
     global.get $~lib/memory/__stack_pointer
     i32.const 20
     i32.add
     global.set $~lib/memory/__stack_pointer
     br $__inlined_func$exceptions/semantics/retFromCatch$218
    end
    local.get $0
    i32.const 2
    i32.eq
    if
     local.get $2
     throw $~lib/error
    end
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   local.get $1
   i32.store
   local.get $1
   i32.const 3824
   call $~lib/string/String.__eq
   i32.eqz
   if
    i32.const 0
    i32.const 3408
    i32.const 41
    i32.const 3
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   global.get $exceptions/semantics/log
   local.tee $0
   i32.store
   local.get $0
   i32.const 3744
   call $~lib/string/String.__eq
   i32.eqz
   if
    i32.const 0
    i32.const 3408
    i32.const 42
    i32.const 3
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i32.const 4
   i32.add
   global.set $~lib/memory/__stack_pointer
  catch_all
   local.get $3
   global.set $~lib/memory/__stack_pointer
   rethrow $~exception-guard
  end
 )
 (func $exceptions/semantics/test_finally_break_continue
  (local $0 i32)
  (local $1 i32)
  (local $2 i32)
  (local $3 i32)
  (local $4 i32)
  (local $5 i32)
  (local $6 i32)
  global.get $~lib/memory/__stack_pointer
  local.set $4
  try $~exception-guard
   global.get $~lib/memory/__stack_pointer
   i32.const 16
   i32.sub
   global.set $~lib/memory/__stack_pointer
   global.get $~lib/memory/__stack_pointer
   i32.const 5080
   i32.lt_s
   if
    i32.const 37872
    i32.const 37920
    i32.const 1
    i32.const 1
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i64.const 0
   i64.store
   global.get $~lib/memory/__stack_pointer
   i64.const 0
   i64.store offset=8
   i32.const 1056
   global.set $exceptions/semantics/log
   loop $for-loop|0
    local.get $0
    i32.const 5
    i32.lt_s
    if
     block $for-break0
      i32.const 0
      local.set $1
      block $finally|1
       local.get $0
       i32.const 1
       i32.eq
       if
        i32.const 3
        local.set $1
        br $finally|1
       end
       local.get $0
       i32.const 3
       i32.eq
       if
        i32.const 4
        local.set $1
        br $finally|1
       end
       local.get $3
       i32.const 10
       i32.add
       local.set $3
      end
      global.get $~lib/memory/__stack_pointer
      global.get $exceptions/semantics/log
      local.tee $5
      i32.store offset=4
      local.get $0
      call $~lib/number/I32#toString
      local.set $6
      global.get $~lib/memory/__stack_pointer
      local.get $6
      i32.store offset=8
      local.get $5
      local.get $6
      call $~lib/string/String.__concat
      global.set $exceptions/semantics/log
      local.get $1
      i32.const 2
      i32.eq
      if
       i32.const 0
       throw $~lib/error
      end
      local.get $1
      i32.const 4
      i32.eq
      local.get $1
      i32.const 3
      i32.ne
      i32.and
      br_if $for-break0
      local.get $0
      i32.const 1
      i32.add
      local.set $0
      br $for-loop|0
     end
    end
   end
   local.get $3
   i32.const 20
   i32.ne
   if
    i32.const 0
    i32.const 3408
    i32.const 70
    i32.const 3
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   global.get $exceptions/semantics/log
   local.tee $0
   i32.store offset=4
   local.get $0
   i32.const 3984
   call $~lib/string/String.__eq
   i32.eqz
   if
    i32.const 0
    i32.const 3408
    i32.const 71
    i32.const 3
    call $~lib/builtins/abort
    unreachable
   end
   i32.const 1056
   global.set $exceptions/semantics/log
   global.get $~lib/memory/__stack_pointer
   local.set $1
   i32.const 0
   local.set $3
   try $try|2
    i32.const 0
    local.set $0
    loop $for-loop|3
     local.get $0
     i32.const 1
     i32.ne
     local.get $0
     i32.const 3
     i32.lt_s
     i32.and
     if
      global.get $~lib/memory/__stack_pointer
      global.get $exceptions/semantics/log
      local.tee $5
      i32.store offset=4
      local.get $5
      i32.const 4016
      call $~lib/string/String.__concat
      global.set $exceptions/semantics/log
      local.get $0
      i32.const 1
      i32.add
      local.set $0
      br $for-loop|3
     end
    end
    global.get $~lib/memory/__stack_pointer
    global.get $exceptions/semantics/log
    local.tee $0
    i32.store offset=4
    local.get $0
    i32.const 3680
    call $~lib/string/String.__concat
    global.set $exceptions/semantics/log
   catch $~lib/error
    
    local.set $2
    local.get $1
    global.set $~lib/memory/__stack_pointer
    global.get $~lib/memory/__stack_pointer
    local.get $2
    i32.store offset=12
    i32.const 2
    local.set $3
   catch_all
    local.get $1
    global.set $~lib/memory/__stack_pointer
    global.get $~lib/memory/__stack_pointer
    global.get $exceptions/semantics/log
    local.tee $0
    i32.store offset=4
    local.get $0
    i32.const 3616
    call $~lib/string/String.__concat
    global.set $exceptions/semantics/log
    rethrow $try|2
   end
   global.get $~lib/memory/__stack_pointer
   global.get $exceptions/semantics/log
   local.tee $0
   i32.store offset=4
   local.get $0
   i32.const 3616
   call $~lib/string/String.__concat
   global.set $exceptions/semantics/log
   local.get $3
   i32.const 2
   i32.eq
   if
    local.get $2
    throw $~lib/error
   end
   global.get $~lib/memory/__stack_pointer
   global.get $exceptions/semantics/log
   local.tee $0
   i32.store offset=4
   local.get $0
   i32.const 4048
   call $~lib/string/String.__eq
   i32.eqz
   if
    i32.const 0
    i32.const 3408
    i32.const 78
    i32.const 3
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i32.const 16
   i32.add
   global.set $~lib/memory/__stack_pointer
  catch_all
   local.get $4
   global.set $~lib/memory/__stack_pointer
   rethrow $~exception-guard
  end
 )
 (func $exceptions/semantics/test_closures_in_try
  (local $0 i32)
  (local $1 i32)
  (local $2 i32)
  (local $3 i32)
  (local $4 i32)
  (local $5 i32)
  (local $6 i32)
  global.get $~lib/memory/__stack_pointer
  local.set $3
  try $~exception-guard
   global.get $~lib/memory/__stack_pointer
   i32.const 16
   i32.sub
   global.set $~lib/memory/__stack_pointer
   global.get $~lib/memory/__stack_pointer
   i32.const 5080
   i32.lt_s
   if
    i32.const 37872
    i32.const 37920
    i32.const 1
    i32.const 1
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i64.const 0
   i64.store
   global.get $~lib/memory/__stack_pointer
   i64.const 0
   i64.store offset=8
   global.get $~lib/memory/__stack_pointer
   i32.const 12
   i32.const 9
   call $~lib/rt/itcms/__new
   local.tee $1
   i32.store
   local.get $1
   i32.const 0
   i32.store offset=4
   local.get $1
   i32.const 0
   i32.store offset=8
   global.get $~lib/memory/__stack_pointer
   i32.const 8
   i32.const 11
   call $~lib/rt/itcms/__new
   local.tee $0
   i32.const 2
   i32.store
   local.get $0
   local.get $1
   i32.store offset=4
   local.get $0
   local.get $1
   i32.const 0
   call $~lib/rt/itcms/__link
   local.get $0
   i32.store offset=4
   global.get $~lib/memory/__stack_pointer
   local.set $5
   try $try|0
    try
     local.get $0
     i32.load offset=4
     global.set $~lib/__closure_env
     local.get $0
     i32.load
     call_indirect (type $0)
     i32.const 1168
     call $exceptions/semantics/thrower
    catch $~lib/error
     
     local.set $6
     local.get $5
     global.set $~lib/memory/__stack_pointer
     global.get $~lib/memory/__stack_pointer
     local.get $6
     i32.store offset=8
     local.get $0
     i32.load offset=4
     global.set $~lib/__closure_env
     local.get $0
     i32.load
     call_indirect (type $0)
    end
   catch $~lib/error
    
    local.set $2
    local.get $5
    global.set $~lib/memory/__stack_pointer
    global.get $~lib/memory/__stack_pointer
    local.get $2
    i32.store offset=12
    i32.const 2
    local.set $4
   catch_all
    local.get $5
    global.set $~lib/memory/__stack_pointer
    local.get $0
    i32.load offset=4
    global.set $~lib/__closure_env
    local.get $0
    i32.load
    call_indirect (type $0)
    rethrow $try|0
   end
   local.get $0
   i32.load offset=4
   global.set $~lib/__closure_env
   local.get $0
   i32.load
   call_indirect (type $0)
   local.get $4
   i32.const 2
   i32.eq
   if
    local.get $2
    throw $~lib/error
   end
   local.get $1
   i32.load offset=8
   i32.const 3
   i32.ne
   if
    i32.const 0
    i32.const 3408
    i32.const 154
    i32.const 3
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i32.const 16
   i32.add
   global.set $~lib/memory/__stack_pointer
  catch_all
   local.get $3
   global.set $~lib/memory/__stack_pointer
   rethrow $~exception-guard
  end
 )
 (func $exceptions/semantics/test_catch_basic
  (local $0 i32)
  (local $1 i32)
  (local $2 i32)
  global.get $~lib/memory/__stack_pointer
  local.set $1
  try $~exception-guard
   global.get $~lib/memory/__stack_pointer
   i32.const 28
   i32.sub
   global.set $~lib/memory/__stack_pointer
   global.get $~lib/memory/__stack_pointer
   i32.const 5080
   i32.lt_s
   if
    i32.const 37872
    i32.const 37920
    i32.const 1
    i32.const 1
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i32.const 0
   i32.const 28
   memory.fill
   global.get $~lib/memory/__stack_pointer
   i32.const 1056
   i32.store
   global.get $~lib/memory/__stack_pointer
   local.set $0
   try
    i32.const 1
    call $~lib/number/I32#toString
    local.set $2
    global.get $~lib/memory/__stack_pointer
    local.get $2
    i32.store offset=8
    i32.const 1168
    local.get $2
    call $~lib/string/String.__concat
    local.set $2
    global.get $~lib/memory/__stack_pointer
    local.get $2
    i32.store offset=4
    local.get $2
    call $exceptions/semantics/thrower
    i32.const 3344
    local.set $0
    global.get $~lib/memory/__stack_pointer
    i32.const 3344
    i32.store
   catch $~lib/error
    
    local.set $2
    local.get $0
    global.set $~lib/memory/__stack_pointer
    global.get $~lib/memory/__stack_pointer
    local.get $2
    i32.store offset=12
    global.get $~lib/memory/__stack_pointer
    local.get $2
    i32.store offset=4
    global.get $~lib/memory/__stack_pointer
    local.get $2
    i32.load offset=8
    local.tee $0
    i32.store
   end
   global.get $~lib/memory/__stack_pointer
   local.get $0
   i32.store offset=4
   local.get $0
   i32.const 3376
   call $~lib/string/String.__eq
   i32.eqz
   if
    i32.const 0
    i32.const 3408
    i32.const 19
    i32.const 3
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   local.set $0
   try
    global.get $~lib/memory/__stack_pointer
    i32.const 12
    i32.sub
    global.set $~lib/memory/__stack_pointer
    global.get $~lib/memory/__stack_pointer
    i32.const 5080
    i32.lt_s
    if
     i32.const 37872
     i32.const 37920
     i32.const 1
     i32.const 1
     call $~lib/builtins/abort
     unreachable
    end
    global.get $~lib/memory/__stack_pointer
    i64.const 0
    i64.store
    global.get $~lib/memory/__stack_pointer
    i32.const 0
    i32.store offset=8
    global.get $~lib/memory/__stack_pointer
    i32.const 16
    i32.const 7
    call $~lib/rt/itcms/__new
    local.tee $2
    i32.store
    global.get $~lib/memory/__stack_pointer
    local.get $2
    i32.store offset=4
    local.get $2
    i32.const 42
    i32.store offset=12
    global.get $~lib/memory/__stack_pointer
    local.get $2
    i32.store offset=4
    global.get $~lib/memory/__stack_pointer
    i32.const 3488
    i32.store offset=8
    global.get $~lib/memory/__stack_pointer
    local.get $2
    i32.const 3488
    call $~lib/error/Error#constructor
    local.tee $2
    i32.store
    global.get $~lib/memory/__stack_pointer
    i32.const 12
    i32.add
    global.set $~lib/memory/__stack_pointer
    local.get $2
    throw $~lib/error
   catch $~lib/error
    
    local.set $2
    local.get $0
    global.set $~lib/memory/__stack_pointer
    global.get $~lib/memory/__stack_pointer
    local.get $2
    i32.store offset=16
    global.get $~lib/memory/__stack_pointer
    local.get $2
    i32.store offset=20
    local.get $2
    i32.const 8
    i32.sub
    i32.load
    i32.const 7
    i32.ne
    if
     i32.const 3520
     i32.const 3408
     i32.const 21
     i32.const 69
     call $~lib/builtins/abort
     unreachable
    end
    global.get $~lib/memory/__stack_pointer
    local.get $2
    i32.store offset=4
    local.get $2
    i32.load offset=12
    local.set $0
    global.get $~lib/memory/__stack_pointer
    local.get $2
    i32.store offset=24
    local.get $2
    if (result i32)
     local.get $2
     i32.const 8
     i32.sub
     i32.load
     i32.const 7
     i32.eq
    else
     i32.const 0
    end
    i32.eqz
    if
     i32.const 0
     i32.const 3408
     i32.const 21
     i32.const 78
     call $~lib/builtins/abort
     unreachable
    end
   end
   local.get $0
   i32.const 42
   i32.ne
   if
    i32.const 0
    i32.const 3408
    i32.const 22
    i32.const 3
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i32.const 28
   i32.add
   global.set $~lib/memory/__stack_pointer
  catch_all
   local.get $1
   global.set $~lib/memory/__stack_pointer
   rethrow $~exception-guard
  end
 )
 (func $exceptions/semantics/test_capture_catch_var
  (local $0 i32)
  (local $1 i32)
  (local $2 i32)
  (local $3 i32)
  (local $4 i32)
  (local $5 i32)
  (local $6 i32)
  (local $7 i32)
  (local $8 i32)
  (local $9 i32)
  global.get $~lib/memory/__stack_pointer
  local.set $5
  try $~exception-guard
   global.get $~lib/memory/__stack_pointer
   i32.const 16
   i32.sub
   global.set $~lib/memory/__stack_pointer
   global.get $~lib/memory/__stack_pointer
   i32.const 5080
   i32.lt_s
   if
    i32.const 37872
    i32.const 37920
    i32.const 1
    i32.const 1
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i64.const 0
   i64.store
   global.get $~lib/memory/__stack_pointer
   i64.const 0
   i64.store offset=8
   global.get $~lib/memory/__stack_pointer
   i32.const 4
   i32.sub
   global.set $~lib/memory/__stack_pointer
   global.get $~lib/memory/__stack_pointer
   i32.const 5080
   i32.lt_s
   if
    i32.const 37872
    i32.const 37920
    i32.const 1
    i32.const 1
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i32.const 0
   i32.store
   global.get $~lib/memory/__stack_pointer
   i32.const 0
   i32.const 1
   call $~lib/rt/itcms/__new
   local.tee $1
   i32.const 4576
   i32.const 0
   memory.copy
   local.get $1
   i32.store
   i32.const 16
   i32.const 4
   call $~lib/rt/itcms/__new
   local.tee $0
   local.get $1
   i32.store
   local.get $0
   local.get $1
   i32.const 0
   call $~lib/rt/itcms/__link
   local.get $0
   local.get $1
   i32.store offset=4
   local.get $0
   i32.const 0
   i32.store offset=8
   local.get $0
   i32.const 0
   i32.store offset=12
   global.get $~lib/memory/__stack_pointer
   i32.const 4
   i32.add
   global.set $~lib/memory/__stack_pointer
   local.get $0
   global.set $exceptions/semantics/handlers
   loop $for-loop|0
    local.get $6
    i32.const 3
    i32.lt_s
    if
     global.get $~lib/memory/__stack_pointer
     local.set $0
     try
      local.get $6
      call $~lib/number/I32#toString
      local.set $1
      global.get $~lib/memory/__stack_pointer
      local.get $1
      i32.store offset=4
      i32.const 4608
      local.get $1
      call $~lib/string/String.__concat
      local.set $1
      global.get $~lib/memory/__stack_pointer
      local.get $1
      i32.store
      local.get $1
      call $exceptions/semantics/thrower
     catch $~lib/error
      
      local.set $1
      local.get $0
      global.set $~lib/memory/__stack_pointer
      global.get $~lib/memory/__stack_pointer
      local.get $1
      i32.store offset=8
      global.get $~lib/memory/__stack_pointer
      i32.const 12
      i32.const 9
      call $~lib/rt/itcms/__new
      local.tee $0
      i32.store offset=12
      local.get $0
      i32.const 1
      i32.store offset=4
      local.get $0
      local.get $1
      i32.store offset=8
      local.get $0
      local.get $1
      i32.const 0
      call $~lib/rt/itcms/__link
      global.get $~lib/memory/__stack_pointer
      global.get $exceptions/semantics/handlers
      local.tee $3
      i32.store
      i32.const 8
      i32.const 10
      call $~lib/rt/itcms/__new
      local.tee $8
      i32.const 1
      i32.store
      local.get $8
      local.get $0
      i32.store offset=4
      local.get $8
      local.get $0
      i32.const 0
      call $~lib/rt/itcms/__link
      global.get $~lib/memory/__stack_pointer
      local.get $8
      i32.store offset=4
      global.get $~lib/memory/__stack_pointer
      i32.const 4
      i32.sub
      global.set $~lib/memory/__stack_pointer
      global.get $~lib/memory/__stack_pointer
      i32.const 5080
      i32.lt_s
      if
       i32.const 37872
       i32.const 37920
       i32.const 1
       i32.const 1
       call $~lib/builtins/abort
       unreachable
      end
      global.get $~lib/memory/__stack_pointer
      i32.const 0
      i32.store
      global.get $~lib/memory/__stack_pointer
      local.get $3
      i32.store
      local.get $3
      i32.load offset=12
      local.tee $4
      i32.const 1
      i32.add
      local.set $7
      global.get $~lib/memory/__stack_pointer
      i32.const 4
      i32.sub
      global.set $~lib/memory/__stack_pointer
      global.get $~lib/memory/__stack_pointer
      i32.const 5080
      i32.lt_s
      if
       i32.const 37872
       i32.const 37920
       i32.const 1
       i32.const 1
       call $~lib/builtins/abort
       unreachable
      end
      global.get $~lib/memory/__stack_pointer
      i32.const 0
      i32.store
      global.get $~lib/memory/__stack_pointer
      local.get $3
      i32.store
      local.get $7
      local.get $3
      i32.load offset=8
      local.tee $0
      i32.const 2
      i32.shr_u
      i32.gt_u
      if
       local.get $7
       i32.const 268435455
       i32.gt_u
       if
        i32.const 4640
        call $~lib/error/RangeError#constructor
        throw $~lib/error
       end
       global.get $~lib/memory/__stack_pointer
       local.get $3
       i32.store
       block $__inlined_func$~lib/rt/itcms/__renew$222
        i32.const 1073741820
        local.get $0
        i32.const 1
        i32.shl
        local.tee $0
        local.get $0
        i32.const 1073741820
        i32.ge_u
        select
        local.tee $0
        i32.const 8
        local.get $7
        local.get $7
        i32.const 8
        i32.le_u
        select
        i32.const 2
        i32.shl
        local.tee $1
        local.get $0
        local.get $1
        i32.gt_u
        select
        local.tee $2
        local.get $3
        i32.load
        local.tee $1
        i32.const 20
        i32.sub
        local.tee $9
        i32.load
        i32.const -4
        i32.and
        i32.const 16
        i32.sub
        i32.le_u
        if
         local.get $9
         local.get $2
         i32.store offset=16
         local.get $1
         local.set $0
         br $__inlined_func$~lib/rt/itcms/__renew$222
        end
        local.get $2
        local.get $9
        i32.load offset=12
        call $~lib/rt/itcms/__new
        local.tee $0
        local.get $1
        local.get $2
        local.get $9
        i32.load offset=16
        local.tee $9
        local.get $2
        local.get $9
        i32.lt_u
        select
        memory.copy
       end
       local.get $0
       local.get $1
       i32.ne
       if
        local.get $3
        local.get $0
        i32.store
        local.get $3
        local.get $0
        i32.store offset=4
        local.get $3
        local.get $0
        i32.const 0
        call $~lib/rt/itcms/__link
       end
       local.get $3
       local.get $2
       i32.store offset=8
      end
      global.get $~lib/memory/__stack_pointer
      i32.const 4
      i32.add
      global.set $~lib/memory/__stack_pointer
      global.get $~lib/memory/__stack_pointer
      local.get $3
      i32.store
      local.get $3
      i32.load offset=4
      local.get $4
      i32.const 2
      i32.shl
      i32.add
      local.get $8
      i32.store
      local.get $3
      local.get $8
      i32.const 1
      call $~lib/rt/itcms/__link
      global.get $~lib/memory/__stack_pointer
      local.get $3
      i32.store
      local.get $3
      local.get $7
      i32.store offset=12
      global.get $~lib/memory/__stack_pointer
      i32.const 4
      i32.add
      global.set $~lib/memory/__stack_pointer
     end
     local.get $6
     i32.const 1
     i32.add
     local.set $6
     br $for-loop|0
    end
   end
   i32.const 20000
   call $exceptions/semantics/churn
   call $~lib/rt/itcms/__collect
   global.get $~lib/memory/__stack_pointer
   global.get $exceptions/semantics/handlers
   local.tee $0
   i32.store offset=4
   local.get $0
   i32.const 0
   call $~lib/array/Array<%28%29=>~lib/string/String>#__get
   local.tee $0
   i32.load offset=4
   global.set $~lib/__closure_env
   local.get $0
   i32.load
   call_indirect (type $3)
   local.set $0
   global.get $~lib/memory/__stack_pointer
   local.get $0
   i32.store
   local.get $0
   i32.const 4816
   call $~lib/string/String.__eq
   i32.eqz
   if
    i32.const 0
    i32.const 3408
    i32.const 144
    i32.const 3
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   global.get $exceptions/semantics/handlers
   local.tee $0
   i32.store offset=4
   local.get $0
   i32.const 1
   call $~lib/array/Array<%28%29=>~lib/string/String>#__get
   local.tee $0
   i32.load offset=4
   global.set $~lib/__closure_env
   local.get $0
   i32.load
   call_indirect (type $3)
   local.set $0
   global.get $~lib/memory/__stack_pointer
   local.get $0
   i32.store
   local.get $0
   i32.const 4848
   call $~lib/string/String.__eq
   i32.eqz
   if
    i32.const 0
    i32.const 3408
    i32.const 145
    i32.const 3
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   global.get $exceptions/semantics/handlers
   local.tee $0
   i32.store offset=4
   local.get $0
   i32.const 2
   call $~lib/array/Array<%28%29=>~lib/string/String>#__get
   local.tee $0
   i32.load offset=4
   global.set $~lib/__closure_env
   local.get $0
   i32.load
   call_indirect (type $3)
   local.set $0
   global.get $~lib/memory/__stack_pointer
   local.get $0
   i32.store
   local.get $0
   i32.const 4880
   call $~lib/string/String.__eq
   i32.eqz
   if
    i32.const 0
    i32.const 3408
    i32.const 146
    i32.const 3
    call $~lib/builtins/abort
    unreachable
   end
   global.get $~lib/memory/__stack_pointer
   i32.const 16
   i32.add
   global.set $~lib/memory/__stack_pointer
  catch_all
   local.get $5
   global.set $~lib/memory/__stack_pointer
   rethrow $~exception-guard
  end
 )
 (func $~start
  memory.size
  i32.const 16
  i32.shl
  i32.const 37848
  i32.sub
  i32.const 1
  i32.shr_u
  global.set $~lib/rt/itcms/threshold
  i32.const 1252
  i32.const 1248
  i32.store
  i32.const 1256
  i32.const 1248
  i32.store
  i32.const 1248
  global.set $~lib/rt/itcms/pinSpace
  i32.const 1348
  i32.const 1344
  i32.store
  i32.const 1352
  i32.const 1344
  i32.store
  i32.const 1344
  global.set $~lib/rt/itcms/toSpace
  i32.const 1444
  i32.const 1440
  i32.store
  i32.const 1448
  i32.const 1440
  i32.store
  i32.const 1440
  global.set $~lib/rt/itcms/fromSpace
  call $exceptions/semantics/test_catch_basic
  call $exceptions/semantics/test_finally_return
  call $exceptions/semantics/test_finally_uncaught
  call $exceptions/semantics/test_finally_break_continue
  call $exceptions/semantics/test_nested_finally
  call $exceptions/semantics/test_rethrow
  call $exceptions/semantics/test_switch_in_try
  call $exceptions/semantics/test_capture_catch_var
  call $exceptions/semantics/test_closures_in_try
  call $exceptions/semantics/test_many_finally_cycles
  call $exceptions/semantics/test_flow_after
  call $exceptions/semantics/test_this
  call $exceptions/semantics/test_void_return
 )
 (func $exceptions/semantics/test_closures_in_try~anonymous|0
  (local $0 i32)
  global.get $~lib/memory/__stack_pointer
  i32.const 4
  i32.sub
  global.set $~lib/memory/__stack_pointer
  global.get $~lib/memory/__stack_pointer
  i32.const 5080
  i32.lt_s
  if
   i32.const 37872
   i32.const 37920
   i32.const 1
   i32.const 1
   call $~lib/builtins/abort
   unreachable
  end
  global.get $~lib/memory/__stack_pointer
  i32.const 0
  i32.store
  global.get $~lib/memory/__stack_pointer
  global.get $~lib/__closure_env
  local.tee $0
  i32.store
  local.get $0
  local.get $0
  i32.load offset=8
  i32.const 1
  i32.add
  i32.store offset=8
  global.get $~lib/memory/__stack_pointer
  i32.const 4
  i32.add
  global.set $~lib/memory/__stack_pointer
 )
 (func $exceptions/semantics/test_capture_catch_var~anonymous|0 (result i32)
  (local $0 i32)
  global.get $~lib/memory/__stack_pointer
  i32.const 8
  i32.sub
  global.set $~lib/memory/__stack_pointer
  global.get $~lib/memory/__stack_pointer
  i32.const 5080
  i32.lt_s
  if
   i32.const 37872
   i32.const 37920
   i32.const 1
   i32.const 1
   call $~lib/builtins/abort
   unreachable
  end
  global.get $~lib/memory/__stack_pointer
  i64.const 0
  i64.store
  global.get $~lib/memory/__stack_pointer
  global.get $~lib/__closure_env
  local.tee $0
  i32.store
  global.get $~lib/memory/__stack_pointer
  local.get $0
  i32.load offset=8
  local.tee $0
  i32.store offset=4
  local.get $0
  i32.load offset=8
  global.get $~lib/memory/__stack_pointer
  i32.const 8
  i32.add
  global.set $~lib/memory/__stack_pointer
 )
)
