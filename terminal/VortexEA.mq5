#property strict
#property version   "0.1.0"
#property description "VORTEX demo-first execution and risk-control scaffold"

#include <Trade/Trade.mqh>
CTrade trade;

input bool   EnableTrading = false;
input double RiskPerTradePct = 0.25;
input double MaxDailyLossPct = 1.5;
input int    MaxOpenPositions = 2;
input int    MaxTradesPerDay = 30;
input int    MaxConsecutiveLosses = 4;
input int    MaxSpreadPoints = 25;
input int    MaxQuoteAgeSeconds = 2;
input ulong  MagicNumber = 8122601;

int trades_today = 0;
int consecutive_losses = 0;
datetime day_start = 0;
double day_start_equity = 0.0;

bool IsDemoAccount()
{
   return (AccountInfoInteger(ACCOUNT_TRADE_MODE) == ACCOUNT_TRADE_MODE_DEMO);
}

void ResetDailyState()
{
   MqlDateTime now; TimeToStruct(TimeCurrent(), now);
   datetime today = StringToTime(StringFormat("%04d.%02d.%02d", now.year, now.mon, now.day));
   if(today != day_start)
   {
      day_start = today;
      day_start_equity = AccountInfoDouble(ACCOUNT_EQUITY);
      trades_today = 0;
      consecutive_losses = 0;
   }
}

int CountOurPositions()
{
   int count = 0;
   for(int i=PositionsTotal()-1; i>=0; --i)
   {
      ulong ticket = PositionGetTicket(i);
      if(ticket > 0 && PositionGetString(POSITION_SYMBOL) == _Symbol &&
         (ulong)PositionGetInteger(POSITION_MAGIC) == MagicNumber) count++;
   }
   return count;
}

bool RiskGate(string &reason)
{
   reason = "";
   if(!IsDemoAccount()) { reason = "DEMO_ACCOUNT_REQUIRED"; return false; }
   if(!TerminalInfoInteger(TERMINAL_CONNECTED)) { reason = "TERMINAL_DISCONNECTED"; return false; }
   if(!MQLInfoInteger(MQL_TRADE_ALLOWED) || !TerminalInfoInteger(TERMINAL_TRADE_ALLOWED)) { reason = "TRADING_NOT_ALLOWED"; return false; }
   MqlTick tick;
   if(!SymbolInfoTick(_Symbol, tick) || tick.time == 0 || (TimeCurrent()-tick.time) > MaxQuoteAgeSeconds) { reason = "STALE_OR_MISSING_TICK"; return false; }
   double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   if(point <= 0 || (tick.ask-tick.bid)/point > MaxSpreadPoints) { reason = "SPREAD_LIMIT"; return false; }
   if(day_start_equity <= 0 || AccountInfoDouble(ACCOUNT_EQUITY) <= day_start_equity*(1.0-MaxDailyLossPct/100.0)) { reason = "DAILY_LOSS_LIMIT"; return false; }
   if(trades_today >= MaxTradesPerDay) { reason = "DAILY_TRADE_LIMIT"; return false; }
   if(consecutive_losses >= MaxConsecutiveLosses) { reason = "LOSS_STREAK_LIMIT"; return false; }
   if(CountOurPositions() >= MaxOpenPositions) { reason = "POSITION_LIMIT"; return false; }
   return true;
}

// No alpha model is installed. This stays false until a strategy has passed
// documented out-of-sample and demo-forward validation.
bool GetValidatedSignal(ENUM_ORDER_TYPE &side, double &stop_distance_points, string &reason)
{
   reason = "NO_VALIDATED_STRATEGY";
   stop_distance_points = 0;
   return false;
}

int OnInit()
{
   trade.SetExpertMagicNumber(MagicNumber);
   trade.SetTypeFillingBySymbol(_Symbol);
   ResetDailyState();
   Print("VORTEX initialized. Trading disabled by default; no strategy loaded.");
   return INIT_SUCCEEDED;
}

void OnTick()
{
   ResetDailyState();
   string gate_reason;
   if(!RiskGate(gate_reason)) { Comment("VORTEX | BLOCKED: ", gate_reason); return; }
   ENUM_ORDER_TYPE side; double stop_points; string signal_reason;
   if(!GetValidatedSignal(side, stop_points, signal_reason)) { Comment("VORTEX | IDLE: ", signal_reason); return; }
   if(!EnableTrading) { Comment("VORTEX | SIGNAL ONLY; execution disabled"); return; }
   // Execution remains locked pending reviewed SL/TP construction,
   // volume sizing, margin checks, and broker retcode handling.
   Comment("VORTEX | EXECUTION LOCKED: implementation review required");
}

void OnTradeTransaction(const MqlTradeTransaction &trans, const MqlTradeRequest &request, const MqlTradeResult &result)
{
   if(trans.type != TRADE_TRANSACTION_DEAL_ADD || trans.deal == 0) return;
   if(!HistoryDealSelect(trans.deal)) return;
   if((ulong)HistoryDealGetInteger(trans.deal, DEAL_MAGIC) != MagicNumber) return;
   if(HistoryDealGetInteger(trans.deal, DEAL_ENTRY) != DEAL_ENTRY_OUT) return;
   double pnl = HistoryDealGetDouble(trans.deal, DEAL_PROFIT) + HistoryDealGetDouble(trans.deal, DEAL_SWAP) + HistoryDealGetDouble(trans.deal, DEAL_COMMISSION);
   if(pnl < 0) consecutive_losses++; else if(pnl > 0) consecutive_losses = 0;
}
