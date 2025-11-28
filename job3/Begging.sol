// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.28;

contract Begging {
	// 合约所有者
	address private owner;

	// 记录每个捐赠者的捐赠金额
	mapping(address => uint256) public donateAmounts;

	// 记录捐赠者地址
	address[] public donors;

	// 捐赠允许时间-开始
	uint256 public immutable startTime;

	// 捐赠允许时间-结束
	uint256 public immutable endTime;

	// 防重入锁
	bool private locked;

	// 捐赠事件
	event Donation(address indexed sender, uint256 amount);

	// 提款事件
	event Withdrawal(address indexed owner, uint256 amount);

	// 仅所有者可调用
	modifier onlyOwner() {
		require(msg.sender == owner, "Only owner can call this function");
		_;
	}

	/// @notice 防重入攻击
	modifier nonReentrant() {
		require(!locked, "No reentrancy");
		locked = true;
		_;
		locked = false;
	}

	/**
	 * @notice 构造函数
	 * @param duration 捐赠持续时间（秒）
	 */
	constructor(uint256 duration) {
		require(duration > 0, "Duration must be greater than 0");
		owner = msg.sender;
		startTime = block.timestamp;
		endTime = startTime + duration;
	}

	/**
	 * @notice 向合约捐赠以太币
	 * @dev 自动更新捐赠者排行榜
	 */
	function donate() external payable nonReentrant {
		require(msg.value > 0, "Amount must be greater than 0");
		require(
			block.timestamp >= startTime && block.timestamp <= endTime,
			"Not in donation period"
		);

		if (donateAmounts[msg.sender] == 0) {
			donors.push(msg.sender);
		}

		// 更新捐赠金额和余额
		donateAmounts[msg.sender] += msg.value;

		// 触发捐赠事件
		emit Donation(msg.sender, msg.value);
	}

	/**
	 * @notice 提取账户所有余额
	 */
	function withdraw() external payable onlyOwner nonReentrant {
		uint256 _balance = address(this).balance;
		require(_balance > 0, "Balance must be greater than 0");

		payable(owner).transfer(_balance);

		emit Withdrawal(owner, _balance);
	}

	/**
	 * @notice 返回捐赠地址的捐赠金额
	 * @param account 捐赠者地址
	 * @return 捐赠总金额
	 */
	function getDonation(address account) public view returns (uint256) {
		require(account != address(0), "Invalid account");

		return donateAmounts[account];
	}

	/**
	 * @notice 获取前 N 名捐赠者
	 * @return topDonors 前 N 名捐赠者地址数组（按金额降序排列）
	 * @return topDonateAmounts 对应的捐赠金额数组
	 */
	function getTopDonors(uint256 n) public view returns (address[] memory topDonors, uint256[] memory topDonateAmounts) {
		uint256 total = donors.length;
		uint256 _n = total > n ? n : total;
		topDonors = new address[](_n);
		topDonateAmounts = new uint256[](_n);

		for (uint256 i = 0; i < total; i++) {
			address donor = donors[i];
			uint256 amount = donateAmounts[donor];

			for (uint256 j = 0; j < _n; j++) {
				if (amount > topDonateAmounts[j]) {
					for (uint256 k = _n - 1; k > j; k--) {
						topDonors[k] = topDonors[k - 1];
						topDonateAmounts[k] = topDonateAmounts[k - 1];
					}
					topDonors[j] = donor;
					topDonateAmounts[j] = amount;
					break;
				}
			}
		}
	}

	/**
	 * @notice 获取合约当前余额
	 * @return 合约当前余额
	 */
	function balance() external view returns (uint256) {
		return address(this).balance;
	}

	/**
	 * @notice 接收以太币的回退函数
	 */
	receive() external payable {
		revert("Please use donate() function");
	}
}
