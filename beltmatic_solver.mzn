% --------------------------
% INPUT DATA
% --------------------------

int: RESULT = 396;  % what to get
int: MAX = 9;  % maximum avaiable number (1..MAX)
int: OPERANDS_AVAIALABLE = -3;  % -3 sub mul add, -2 mul add, -1 add
int: MAX_N = 15;  % max number of operands/operators in expression

% --------------------------
% PARAMS
% --------------------------

int: MAX_STACK = MAX_N div 2 + 1;  % max stack depth

var 1..MAX_N: N;                % actual number of operands/operators
var int: NUM_OF_OPERANDS;

constraint N < 100;  % sanity check
constraint N > 0;
constraint (N mod 2) = 1;

constraint NUM_OF_OPERANDS = (N div 2);

var int: STACK;       % stack depth
constraint STACK = (NUM_OF_OPERANDS + 1);

int: ERR_EMPTY = -100000;
int: ERR_MAX = 100000;

array[1..MAX_N] of var OPERANDS_AVAIALABLE..MAX: val;  % result expression, in postfix notation



% --------------------------
% stack model
% --------------------------
% S[i,s] — stack element, on i-th position (1..MAX_STACK) after step s (0..MAX_N)
array[1..MAX_STACK, 0..MAX_N] of var int: S;

% sp[s] — size_of_stack (number of filled cells) after step s
array[0..MAX_N] of var 0..MAX_STACK: sp;

% return negative number on error
function var int: oper(var int: a, var int: b, var int: t) =
  if (a > 0 /\ b > 0) then
    if t = -1 then a + b
    elseif t = -2 then a * b
    elseif t = 3 then a - b
    else ERR_EMPTY endif
  else
    ERR_EMPTY
  endif;

% initialization: empty stack (step 0)
constraint sp[0] = 0;
constraint forall(i in 1..MAX_STACK)( S[i,0] = ERR_EMPTY );

constraint forall(i in (N+1)..MAX_N)( val[i] = 0 );


% counters (for constraints)
function var int: count_op(array[1..MAX_N] of var int: val) = (
   sum([bool2int(val[i] = -1) | i in 1..MAX_N]) +
   sum([bool2int(val[i] = -2) | i in 1..MAX_N]) +
   sum([bool2int(val[i] = -3) | i in 1..MAX_N])
);

function var int: count_add(array[1..MAX_N] of var int: val) = (
   sum([bool2int(val[i] = -1) | i in 1..MAX_N])
);

function var int: count_mul(array[1..MAX_N] of var int: val) = (
   sum([bool2int(val[i] = -2) | i in 1..MAX_N])
);

function var int: count_sub(array[1..MAX_N] of var int: val) = (
   sum([bool2int(val[i] = -3) | i in 1..MAX_N])
);

% num of operands constraint
constraint count_op(val) = NUM_OF_OPERANDS;

% transition rules
constraint
  forall(k in 1..MAX_N) (
    if 1 <= val[k] then  % value is number - push
      sp[k] = sp[k-1] + 1 /\
      sp[k] <= MAX_STACK /\
      forall(i in 1..MAX_STACK)(
        if i < sp[k] then
          S[i,k] = S[i,k-1]               % copy previous stack
        elseif i = sp[k] then
          S[i,k] = val[k]                 % add new top
        else
          S[i,k] = ERR_EMPTY
        endif
      )
    elseif val[k] = 0 then % skip
      sp[k] = sp[k-1] /\
      forall(i in 1..MAX_STACK)(
          S[i,k] = S[i,k-1]               % copy previous stack
      )
    elseif (OPERANDS_AVAIALABLE <= val[k] /\ val[k] <= -1 ) then % binary operation
      if (sp[k-1] >= 2) then
        sp[k] = sp[k-1] - 1 /\
        forall(i in 1..MAX_STACK)(
          if i < sp[k] then
            S[i,k] = S[i,k-1]             % copy previous stack (except 2 top)
          elseif i = sp[k] then
            let {
              var int: a = S[sp[k-1]-1, k-1],   % operand 1th (a)
              var int: b = S[sp[k-1],   k-1],    % operand 2nd (b)
              var int: c = val[k]  % operation
            } in
              S[i,k] = oper(a, b, c)
          else
            S[i,k] = ERR_EMPTY
          endif
        )
      else 
        % not enough arguments => error: stack empty, ERR_EMPTY
        sp[k] = 0 /\
        forall(i in 1..MAX_STACK)( S[i,k] = ERR_EMPTY )
      
      endif
    endif
  );



array[1..MAX_N] of var int: idx = [ if (sp[k] = 1) /\ (S[1,k] = RESULT) then k else ERR_MAX endif | k in 1..MAX_N ];
var int: last_index = min(idx);
constraint last_index >= 1;
constraint last_index < ERR_MAX;
constraint sp[last_index] = 1;
constraint S[1,last_index] = RESULT;
constraint N = last_index;

solve :: int_search([N], smallest, indomain_min) minimize N;  % search from min N to max.
%solve minimize N;
% you can add other constraints
%solve minimize N*1000 - count_sub(val);

output [
  "expression: ", show([fix(val[i]) | i in 1..N]), "\n",
% debug output,
  "N: ", show(N), "\n",
  "sp: ", show([fix(sp[i]) | i in 0..MAX_N]), "\n",
  "Stack by step (rows = positions 1..", show(MAX_STACK), ", cols = steps 0..", show(MAX_STACK), "):\n",
  concat([ show([ fix(S[i,s]) | i in 1..MAX_STACK ]) ++ "\n" | s in 0..MAX_N ])
];
