// SPDX-License-Identifier: MIT

pragma solidity 0.7.0;

import "./IERC20.sol";
import "./IMintableToken.sol";
import "./IDividends.sol";
import "./SafeMath.sol";

contract Token is IERC20, IMintableToken, IDividends {
    // ------------------------------------------ //
    // ----- BEGIN: DO NOT EDIT THIS SECTION ---- //
    // ------------------------------------------ //
    using SafeMath for uint256;
    uint256 public totalSupply;
    uint256 public decimals = 18;
    string public name = "Test token";
    string public symbol = "TEST";
    mapping(address => uint256) public balanceOf;
    // ------------------------------------------ //
    // ----- END: DO NOT EDIT THIS SECTION ------ //
    // ------------------------------------------ //

    /* TASK 1.var declaration */

    mapping(address => mapping(address => uint256)) private allowances_;

    mapping(address => uint256) private dividends_;

    address[] private holders;
    mapping(address => uint256) private holderIndex;

    /* TASK2. internal functions */

    function _updateHolder(address holder) internal {
        if (balanceOf[holder] > 0) {
            if (holderIndex[holder] == 0) {
                holders.push(holder);
                holderIndex[holder] = holders.length;
            }
        } else {
            uint256 idx = holderIndex[holder];

            if (idx != 0) {
                uint256 last = holders.length;

                if (idx != last) {
                    address moved = holders[last - 1];
                    holders[idx - 1] = moved;
                    holderIndex[moved] = idx;
                }

                holders.pop();
                holderIndex[holder] = 0;
            }
        }
    }

    // TASK 3. function //
    // IERC20

    function allowance(
        address owner,
        address spender
    ) external view override returns (uint256) {
        return allowances_[owner][spender];
    }

    function transfer(
        address to,
        uint256 value
    ) external override returns (bool) {
        require(balanceOf[msg.sender] >= value);

        balanceOf[msg.sender] = balanceOf[msg.sender].sub(value);
        balanceOf[to] = balanceOf[to].add(value);

        _updateHolder(msg.sender);
        _updateHolder(to);

        return true;
    }

    function approve(
        address spender,
        uint256 value
    ) external override returns (bool) {
        allowances_[msg.sender][spender] = value;
        return true;
    }

    function transferFrom(
        address from,
        address to,
        uint256 value
    ) external override returns (bool) {
        require(balanceOf[from] >= value);
        require(allowances_[from][msg.sender] >= value);

        allowances_[from][msg.sender] = allowances_[from][msg.sender].sub(
            value
        );

        balanceOf[from] = balanceOf[from].sub(value);
        balanceOf[to] = balanceOf[to].add(value);

        _updateHolder(from);
        _updateHolder(to);

        return true;
    }

    // // IMintableToken
    function mint() external payable override {
        require(msg.value > 0);

        balanceOf[msg.sender] = balanceOf[msg.sender].add(msg.value);
        totalSupply = totalSupply.add(msg.value);

        _updateHolder(msg.sender);
    }

    function burn(address payable dest) external override {
        uint256 amount = balanceOf[msg.sender];

        balanceOf[msg.sender] = 0;
        totalSupply = totalSupply.sub(amount);

        _updateHolder(msg.sender);

        dest.transfer(amount);
    }

    //  IDividends

    function getNumTokenHolders() external view override returns (uint256) {
        return holders.length;
    }

    function getTokenHolder(
        uint256 index
    ) external view override returns (address) {
        return holders[index - 1];
    }

    function recordDividend() external payable override {
        require(msg.value > 0);

        for (uint256 i = 0; i < holders.length; i++) {
            address holder = holders[i];

            uint256 payout = msg.value.mul(balanceOf[holder]).div(totalSupply);

            dividends_[holder] = dividends_[holder].add(payout);
        }
    }

    function getWithdrawableDividend(
        address payee
    ) external view override returns (uint256) {
        return dividends_[payee];
    }

    function withdrawDividend(address payable dest) external override {
        uint256 amount = dividends_[msg.sender];

        dividends_[msg.sender] = 0;

        dest.transfer(amount);
    }
}
