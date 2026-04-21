import React from 'react';
import { View, Text, StyleSheet } from 'react-native';

interface Props {
  symbol: string;
  closePrice: number;
  livePrice?: number;
  rsi?: number;
  macdHistogram?: number;
  source?: string;
  updatedAt?: string;
}

const MarketWatchlistCard: React.FC<Props> = ({
  symbol,
  closePrice,
  livePrice,
  rsi,
  macdHistogram,
  source,
  updatedAt,
}) => {
  return (
    <View style={styles.card}>
      <View style={styles.headerRow}>
        <Text style={styles.symbol}>{symbol}</Text>
        <View style={styles.badge}>
          <Text style={styles.badgeText}>{source || 'DB'}</Text>
        </View>
      </View>
      <Text style={styles.priceRow}>
        Close:{' '}
        <Text style={styles.priceValue}>
          {closePrice.toLocaleString('id-ID')}
        </Text>{' '}
        | Live:{' '}
        <Text style={styles.priceValue}>
          {(livePrice ?? closePrice).toLocaleString('id-ID')}
        </Text>
      </Text>
      <Text style={styles.metaRow}>
        RSI: <Text style={styles.metaValue}>{rsi?.toFixed(2) ?? '-'}</Text> |
        MACD:{' '}
        <Text style={styles.metaValue}>{macdHistogram?.toFixed(2) ?? '-'}</Text>
      </Text>
      {updatedAt && <Text style={styles.updatedAt}>Update: {updatedAt}</Text>}
    </View>
  );
};

const styles = StyleSheet.create({
  card: {
    backgroundColor: '#0b1e24',
    borderRadius: 14,
    borderWidth: 1,
    borderColor: '#164e63',
    padding: 14,
    marginBottom: 10,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.12,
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
    backgroundColor: '#0891b2',
    borderRadius: 8,
    paddingHorizontal: 8,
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
  metaRow: {
    color: '#fbbf24',
    fontSize: 13,
    marginBottom: 2,
  },
  metaValue: {
    color: '#fbbf24',
    fontWeight: 'bold',
  },
  updatedAt: {
    color: '#a5f3fc',
    fontSize: 12,
    marginTop: 2,
  },
});

export default MarketWatchlistCard;
