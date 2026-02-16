// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.10;

import {AggregatorInterface} from '../dependencies/chainlink/AggregatorInterface.sol';
import {IPyth} from '../interfaces/IPyth.sol';

contract PythAggregatorAdapter is AggregatorInterface {
  IPyth public immutable PYTH;
  bytes32 public immutable PRICE_ID;
  uint256 public immutable MAX_STALENESS;

  constructor(address pyth, bytes32 priceId, uint256 maxStaleness) {
    PYTH = IPyth(pyth);
    PRICE_ID = priceId;
    MAX_STALENESS = maxStaleness;
  }

  /// @notice Returns the latest price normalized to 8 decimals
  function latestAnswer() external view override returns (int256) {
    IPyth.Price memory price = PYTH.getPriceUnsafe(PRICE_ID);

    if (block.timestamp - price.publishTime > MAX_STALENESS) {
      revert('STALE_PRICE');
    }

    // Normalize to 8 decimals
    if (price.expo >= 0) {
      return int256(price.price) * int256(10 ** (uint256(uint32(price.expo)) + 8));
    } else {
      uint256 absExpo = uint256(uint32(-price.expo));
      if (absExpo <= 8) {
        return int256(price.price) * int256(10 ** (8 - absExpo));
      } else {
        return int256(price.price) / int256(10 ** (absExpo - 8));
      }
    }
  }

  /// @notice Returns the publish time of the latest Pyth price update.
  function latestTimestamp() external view override returns (uint256) {
    IPyth.Price memory price = PYTH.getPriceUnsafe(PRICE_ID);
    return price.publishTime;
  }

  /// @notice Not applicable for Pyth, since there's no round id returns 0.
  function latestRound() external pure override returns (uint256) {
    return 0;
  }

  /// @notice Not applicable for Pyth, since there's no round id returns 0.
  function getAnswer(uint256) external view override returns (int256) {
    return 0;
  }

  /// @notice Not applicable for Pyth, since there's no round id returns 0.
  function getTimestamp(uint256) external pure override returns (uint256) {
    return 0;
  }
}
