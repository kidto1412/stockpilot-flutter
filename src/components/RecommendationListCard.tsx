import React from 'react';
import { View, Text, StyleSheet } from 'react-native';
import { StockRecommendation } from '@/types/stock-analyzer';

interface Props {
  recommendation: StockRecommendation;
}

const actionColor: Record<string, string> = {
  BUY: '#22c55e',
  SELL: '#ef4444',
  HOLD: '#64748b',
  WATCH: '#f59e0b',
  AVOID: '#a1a1aa',
};

const RecommendationListCard: React.FC<Props> = ({ recommendation }) => {
  return (
    <View style={[styles.card, { borderLeftColor: actionColor[recommendation.action] || '#38bdf8' }] ]}>
      <View style={styles.headerRow}>
        <Text style={styles.symbol}>{recommendation.stock.symbol}</Text>
        <View style={[styles.badge, { backgroundColor: actionColor[recommendation.action] || '#38bdf8' }] }>
          <Text style={styles.badgeText}>{recommendation.action}</Text>
        </View>
      </View>
      <Text style={styles.priceRow}>
        Entry: <Text style={styles.priceValue}>{recommendation.strategy.entryPrice.toLocaleString('id-ID')}</Text> | TP1: <Text style={styles.priceValue}>{recommendation.strategy.takeProfit1.toLocaleString('id-ID')}</Text> | SL: <Text style={styles.priceValue}>{recommendation.strategy.cutLoss.toLocaleString('id-ID')}</Text>
      </Text>
      <Text style={styles.confidence}>Confidence: {recommendation.confidence}</Text>
      <Text style={styles.reason} numberOfLines={2}>
        {recommendation.reasons[0]}
      </Text>
    </View>
  );
};

const styles = StyleSheet.create({
  card: {
    backgroundColor: '#0b1e24',
    borderRadius: 14,
    borderWidth: 1,
    borderColor: '#164e63',
    borderLeftWidth: 6,
    padding: 14,
    marginBottom: 12,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.15,
    shadowRadius: 4,
    elevation: 2,
  },
  headerRow: {
    flexDirection: 'row',
    alignItems: 'center',
    marginBottom: 4,
  },
  symbol: {
    color: '#e0f2fe',
    fontSize: 18,
    fontWeight: 'bold',
    marginRight: 10,
  },
  badge: {
    borderRadius: 8,
    paddingHorizontal: 10,
    paddingVertical: 2,
    alignSelf: 'flex-start',
  },
  badgeText: {
    color: '#fff',
    fontWeight: '700',
    fontSize: 12,
  },
  priceRow: {
    color: '#bae6fd',
    fontSize: 14,
    marginBottom: 2,
  },
  priceValue: {
    color: '#38bdf8',
    fontWeight: 'bold',
  },
  confidence: {
    color: '#fbbf24',
    fontSize: 13,
    marginBottom: 2,
  },
  reason: {
    color: '#a5f3fc',
    fontSize: 13,
    marginTop: 2,
  },
});

export default RecommendationListCard;
