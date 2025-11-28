// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.28;

interface IERC20 {
	function name() external view returns (string memory);
	function symbol() external view returns (string memory);
	function decimals() external view returns (uint8);
	function totalSupply() external view returns (uint256);
	function balanceOf(address _owner) external view returns (uint256 balance);
	function transfer(address _to, uint256 _value) external returns (bool success);
	function transferFrom(address _from, address _to, uint256 _value) external returns (bool success);
	function approve(address _spender, uint256 _value) external returns (bool success);
	function allowance(address _owner, address _spender) external view returns (uint256 remaining);

	event Transfer(address indexed from, address indexed to, uint256 value);
	event Approval(address indexed owner, address indexed spender, uint256 value);
}

contract ERC20Token is IERC20 {
	// 代币名称
	string private _name = "MyToken";

	// 代币符号
	string private _symbol = "MKT";

	// 小数位数
	uint8 private _decimals = 18;

	// 代币总发行量
	uint256 private _totalSupply;

	// 所有者地址
	address private _owner;

    // 存储用户余额
	mapping(address => uint256) private _balances;

    // 存储用户授权额度
	mapping(address => mapping(address => uint256)) private _allowances;

	// 修饰符：仅所有者可调用
	modifier onlyOwner() {
		require(msg.sender == _owner, "ERC20: caller is not the owner");
		_;
	}

	constructor(uint256 initialSupply) {
		_totalSupply = initialSupply;
		_owner = msg.sender;
		_balances[msg.sender] = initialSupply;

		// 触发 Transfer 事件
		emit Transfer(address(0), msg.sender, initialSupply);
	}

	// 返回代币名称
	function name() public view returns (string memory) {
		return _name;
	}

	// 返回代币符号
	function symbol() public view returns (string memory) {
		return _symbol;
	}

	// 返回小数位数
	function decimals() public view returns (uint8) {
		return _decimals;
	}

	// 代币总发行量
	function totalSupply() public view returns (uint256) {
		return _totalSupply;
	}

	// 返回账号拥有的代币数量
	function balanceOf(address account) public view returns (uint256) {
		return _balances[account];
	}

	// 转账
	function transfer(address to, uint256 value) public returns (bool) {
		require(_balances[msg.sender] >= value, "ERC20: Insufficient balance");
		require(to != address(0), "ERC20: Invalid recipient address");

		// 先更新账户余额
		_balances[msg.sender] -= value;
		_balances[to] += value;

		// 触发 Transfer 事件
		emit Transfer(msg.sender, to, value);

		return true;
	}

	// 代扣转账
	function transferFrom(address from, address to, uint256 value) public returns (bool) {
		uint256 currentAllowance = _allowances[from][msg.sender];
		require(currentAllowance >= value, "ERC20: Insufficient allowance");

		_transfer(from, to, value);
		// 减少授权额度
		_approve(from, msg.sender, currentAllowance - value);

		return true;
	}

	function _transfer(address from, address to, uint256 value) internal {
		uint256 fromBalance = _balances[from];
		require(fromBalance >= value, "ERC20: Insufficient balance");
		require(to != address(0), "ERC20: Invalid recipient address");

		// 更新账户余额
		_balances[from] = fromBalance - value;
		_balances[to] += value;

		emit Transfer(from, to, value);
	}

	// 授权
	function approve(address spender, uint256 value) public returns (bool) {
		require(spender != address(0), "ERC20: Invalid spender address");

		// 更新授权额度
		_approve(msg.sender, spender, value);

		emit Approval(msg.sender, spender, value);

		return true;
	}

	// 更新授权额度
	function _approve(address owner, address spender, uint256 value) internal {
		_allowances[owner][spender] = value;
	}

	// 返回授权额度
	function allowance(address account, address spender) public view returns (uint256) {
		return _allowances[account][spender];
	}

	// 铸造新代币（仅所有者可调用）
	function mint(address to, uint256 value) public onlyOwner {
		require(to != address(0), "ERC20: mint to the zero address");
		require(value > 0, "ERC20: mint value must be greater than zero");

		_totalSupply += value;
		_balances[to] += value;

		emit Transfer(address(0), to, value);
	}
}
