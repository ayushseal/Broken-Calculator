class_name ExpressionParser
extends RefCounted
## Safe recursive-descent mathematical expression parser (no arbitrary code evaluation).
## Supports +, -, *, /, unary -, parentheses, operator precedence, and division-by-zero checks.

enum ErrorCode {
	NONE,
	ERR_EMPTY,
	ERR_SYNTAX,
	ERR_DIV_ZERO,
	ERR_MISMATCHED_PARENS,
}

class ParseResult extends RefCounted:
	var ok: bool = false
	var value: float = 0.0
	var error_code: ErrorCode = ErrorCode.NONE
	var error_message: String = ""

var _tokens: Array[String] = []
var _pos: int = 0
var _error_code: ErrorCode = ErrorCode.NONE
var _error_message: String = ""


func evaluate(expr: String) -> ParseResult:
	var res := ParseResult.new()
	_tokens.clear()
	_pos = 0
	_error_code = ErrorCode.NONE
	_error_message = ""

	var cleaned: String = expr.strip_edges().replace(" ", "")
	if cleaned.is_empty():
		res.error_code = ErrorCode.ERR_EMPTY
		res.error_message = "Empty expression"
		return res

	if not _tokenize(cleaned):
		res.error_code = _error_code
		res.error_message = _error_message
		return res

	var val: float = _parse_expression()
	if _error_code != ErrorCode.NONE:
		res.error_code = _error_code
		res.error_message = _error_message
		return res

	if _pos < _tokens.size():
		res.error_code = ErrorCode.ERR_SYNTAX
		res.error_message = "Unexpected token: %s" % _tokens[_pos]
		return res

	res.ok = true
	res.value = val
	return res


func _tokenize(text: String) -> bool:
	var i: int = 0
	var n: int = text.length()
	while i < n:
		var ch: String = text.substr(i, 1)
		if _is_digit(ch) or ch == ".":
			var num_str: String = ""
			var dot_count: int = 0
			while i < n:
				var c: String = text.substr(i, 1)
				if _is_digit(c):
					num_str += c
					i += 1
				elif c == ".":
					dot_count += 1
					if dot_count > 1:
						_set_error(ErrorCode.ERR_SYNTAX, "Multiple decimals in number")
						return false
					num_str += c
					i += 1
				else:
					break
			if num_str == ".":
				_set_error(ErrorCode.ERR_SYNTAX, "Invalid standalone decimal point")
				return false
			_tokens.append(num_str)
		elif ch in ["+", "-", "*", "/", "(", ")"]:
			_tokens.append(ch)
			i += 1
		else:
			_set_error(ErrorCode.ERR_SYNTAX, "Invalid character: %s" % ch)
			return false
	return true


func _parse_expression() -> float:
	var left: float = _parse_term()
	while _error_code == ErrorCode.NONE and _pos < _tokens.size():
		var tok: String = _tokens[_pos]
		if tok == "+" or tok == "-":
			_pos += 1
			var right: float = _parse_term()
			if _error_code != ErrorCode.NONE:
				return 0.0
			if tok == "+":
				left += right
			else:
				left -= right
		else:
			break
	return left


func _parse_term() -> float:
	var left: float = _parse_factor()
	while _error_code == ErrorCode.NONE and _pos < _tokens.size():
		var tok: String = _tokens[_pos]
		if tok == "*" or tok == "/":
			_pos += 1
			var right: float = _parse_factor()
			if _error_code != ErrorCode.NONE:
				return 0.0
			if tok == "*":
				left *= right
			else:
				if absf(right) < 1e-9:
					_set_error(ErrorCode.ERR_DIV_ZERO, "Division by zero")
					return 0.0
				left /= right
		else:
			break
	return left


func _parse_factor() -> float:
	if _pos >= _tokens.size():
		_set_error(ErrorCode.ERR_SYNTAX, "Unexpected end of expression")
		return 0.0

	var tok: String = _tokens[_pos]
	if tok == "-":
		_pos += 1
		return -_parse_factor()
	if tok == "+":
		_pos += 1
		return _parse_factor()
	if tok == "(":
		_pos += 1
		var val: float = _parse_expression()
		if _error_code != ErrorCode.NONE:
			return 0.0
		if _pos >= _tokens.size() or _tokens[_pos] != ")":
			_set_error(ErrorCode.ERR_MISMATCHED_PARENS, "Missing closing parenthesis")
			return 0.0
		_pos += 1
		return val
	if tok == ")":
		_set_error(ErrorCode.ERR_MISMATCHED_PARENS, "Unexpected closing parenthesis")
		return 0.0
	if _is_number_token(tok):
		_pos += 1
		return float(tok)

	_set_error(ErrorCode.ERR_SYNTAX, "Unexpected token: %s" % tok)
	return 0.0


func _set_error(code: ErrorCode, msg: String) -> void:
	if _error_code == ErrorCode.NONE:
		_error_code = code
		_error_message = msg


func _is_digit(ch: String) -> bool:
	return ch >= "0" and ch <= "9"


func _is_number_token(tok: String) -> bool:
	if tok.is_empty():
		return false
	var first: String = tok.substr(0, 1)
	return _is_digit(first) or first == "."
