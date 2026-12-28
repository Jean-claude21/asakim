import 'package:asakim/core/ui.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:flutter/material.dart';

/// How each gesture is said, everywhere the same.
String gestureTitle(Texts t, MoveType g) => switch (g) {
  MoveType.sell => t.gSell,
  MoveType.buy => t.gBuy,
  MoveType.make => t.gMake,
  MoveType.collect => t.gCollect,
  MoveType.pay => t.gPay,
  MoveType.expense => t.gExpense,
  MoveType.draw => t.gDraw,
  MoveType.put => t.gPut,
  MoveType.transfer => t.gTransfer,
  MoveType.countBox => t.gCountBox,
  MoveType.countItem => t.gCountItem,
  MoveType.openDebt => t.gOpenDebt,
};

String gestureHint(Texts t, MoveType g) => switch (g) {
  MoveType.sell => t.gSellHint,
  MoveType.buy => t.gBuyHint,
  MoveType.make => t.gMakeHint,
  MoveType.collect => t.gCollectHint,
  MoveType.pay => t.gPayHint,
  MoveType.expense => t.gExpenseHint,
  MoveType.draw => t.gDrawHint,
  MoveType.put => t.gPutHint,
  MoveType.transfer => t.gTransferHint,
  MoveType.countBox => t.gCountBoxHint,
  MoveType.countItem => t.gCountItemHint,
  MoveType.openDebt => t.gOpenDebtHint,
};

IconData gestureIcon(MoveType g) => switch (g) {
  MoveType.sell => Icons.sell_outlined,
  MoveType.buy => Icons.shopping_basket_outlined,
  MoveType.make => Icons.blender_outlined,
  MoveType.collect => Icons.call_received,
  MoveType.pay => Icons.call_made,
  MoveType.expense => Icons.receipt_long_outlined,
  MoveType.draw => Icons.home_outlined,
  MoveType.put => Icons.add_card_outlined,
  MoveType.transfer => Icons.swap_horiz,
  MoveType.countBox => Icons.calculate_outlined,
  MoveType.countItem => Icons.inventory_2_outlined,
  MoveType.openDebt => Icons.history,
};
