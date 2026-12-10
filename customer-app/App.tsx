import React, { useEffect, useState } from 'react';
import {
  ActivityIndicator, Alert, SafeAreaView, ScrollView, StyleSheet,
  Text, TextInput, TouchableOpacity, View
} from 'react-native';
import { StatusBar } from 'expo-status-bar';
import type { Session } from '@supabase/supabase-js';
import { supabase, supabaseConfigured } from './src/lib/supabase';

type CustomerLink = { client_ref: string };
type Snapshot = {
  total_invested: number | null;
  current_value: number | null;
  as_of: string | null;
};

const money = (value: number | null | undefined) =>
  new Intl.NumberFormat('en-IN', { style: 'currency', currency: 'INR', maximumFractionDigits: 0 }).format(value || 0);

export default function App() {
  const [session, setSession] = useState<Session | null>(null);
  const [phone, setPhone] = useState('+91');
  const [otp, setOtp] = useState('');
  const [otpSent, setOtpSent] = useState(false);
  const [busy, setBusy] = useState(false);
  const [snapshot, setSnapshot] = useState<Snapshot | null>(null);
  const [loadingPortfolio, setLoadingPortfolio] = useState(false);

  useEffect(() => {
    supabase.auth.getSession().then(({ data }) => setSession(data.session));
    const { data } = supabase.auth.onAuthStateChange((_event, nextSession) => setSession(nextSession));
    return () => data.subscription.unsubscribe();
  }, []);

  useEffect(() => {
    if (session?.user) loadPortfolio();
    else setSnapshot(null);
  }, [session?.user?.id]);

  async function sendOtp() {
    if (!/^\+91[6-9]\d{9}$/.test(phone.replace(/\s/g, ''))) {
      Alert.alert('Check mobile number', 'Enter a valid Indian mobile number with +91.');
      return;
    }
    setBusy(true);
    const { error } = await supabase.auth.signInWithOtp({
      phone: phone.replace(/\s/g, ''),
      options: { channel: 'sms' }
    });
    setBusy(false);
    if (error) Alert.alert('OTP could not be sent', error.message);
    else setOtpSent(true);
  }

  async function verifyOtp() {
    if (!/^\d{6}$/.test(otp)) {
      Alert.alert('Invalid OTP', 'Enter the 6-digit code sent to your mobile.');
      return;
    }
    setBusy(true);
    const { error } = await supabase.auth.verifyOtp({
      phone: phone.replace(/\s/g, ''),
      token: otp,
      type: 'sms'
    });
    setBusy(false);
    if (error) Alert.alert('Verification failed', error.message);
  }

  async function loadPortfolio() {
    if (!session?.user) return;
    setLoadingPortfolio(true);
    const { data: links, error: linkError } = await supabase
      .from('rnk_customer_links')
      .select('client_ref')
      .eq('user_id', session.user.id)
      .eq('active', true)
      .limit(1);
    if (linkError || !links?.length) {
      setSnapshot(null);
      setLoadingPortfolio(false);
      return;
    }
    const link = links[0] as CustomerLink;
    const { data } = await supabase
      .from('rnk_customer_portfolio_snapshots')
      .select('total_invested,current_value,as_of')
      .eq('client_ref', link.client_ref)
      .order('as_of', { ascending: false })
      .limit(1)
      .maybeSingle();
    setSnapshot(data as Snapshot | null);
    setLoadingPortfolio(false);
  }

  async function signOut() {
    await supabase.auth.signOut();
    setOtp('');
    setOtpSent(false);
  }

  if (!supabaseConfigured) {
    return <SafeAreaView style={styles.center}><Text style={styles.brand}>RNK FINWEALTH</Text><Text style={styles.muted}>Add Supabase URL and publishable/anon key to customer-app/.env before starting the app.</Text></SafeAreaView>;
  }

  if (!session) {
    return (
      <SafeAreaView style={styles.screen}>
        <StatusBar style="dark" />
        <View style={styles.login}>
          <View style={styles.logo}><Text style={styles.logoText}>RNK</Text></View>
          <Text style={styles.brand}>RNK FINWEALTH</Text>
          <Text style={styles.tagline}>Your investments, in one place.</Text>
          <Text style={styles.heading}>{otpSent ? 'Verify your mobile' : 'Welcome back'}</Text>
          <Text style={styles.muted}>{otpSent ? 'Enter the 6-digit OTP sent by SMS.' : 'Sign in securely to view your mutual fund portfolio.'}</Text>
          {!otpSent ? (
            <TextInput value={phone} onChangeText={setPhone} keyboardType="phone-pad" autoComplete="tel" style={styles.input} placeholder="+91 98765 43210" />
          ) : (
            <TextInput value={otp} onChangeText={setOtp} keyboardType="number-pad" maxLength={6} style={styles.input} placeholder="6-digit OTP" />
          )}
          <TouchableOpacity style={styles.button} disabled={busy} onPress={otpSent ? verifyOtp : sendOtp}>
            {busy ? <ActivityIndicator color="#fff" /> : <Text style={styles.buttonText}>{otpSent ? 'Verify OTP' : 'Send OTP'}</Text>}
          </TouchableOpacity>
          {otpSent && <TouchableOpacity onPress={() => { setOtpSent(false); setOtp(''); }}><Text style={styles.link}>Change mobile number</Text></TouchableOpacity>}
          <Text style={styles.disclaimer}>Mutual fund investments are subject to market risks. Read all scheme related documents carefully.</Text>
        </View>
      </SafeAreaView>
    );
  }

  const invested = Number(snapshot?.total_invested || 0);
  const current = Number(snapshot?.current_value || 0);
  const gain = current - invested;

  return (
    <SafeAreaView style={styles.screen}>
      <StatusBar style="dark" />
      <ScrollView contentContainerStyle={styles.content}>
        <View style={styles.header}>
          <View><Text style={styles.brand}>RNK FINWEALTH</Text><Text style={styles.muted}>Customer Portfolio</Text></View>
          <TouchableOpacity onPress={signOut}><Text style={styles.link}>Sign out</Text></TouchableOpacity>
        </View>
        <Text style={styles.greeting}>My Portfolio</Text>
        {loadingPortfolio ? <ActivityIndicator color="#08745B" /> : snapshot ? (
          <>
            <View style={styles.hero}>
              <Text style={styles.heroLabel}>Current portfolio value</Text>
              <Text style={styles.heroValue}>{money(current)}</Text>
              <Text style={styles.heroLabel}>Invested {money(invested)}</Text>
              <Text style={styles.gain}>Overall gain / loss {money(gain)}</Text>
              <Text style={styles.heroLabel}>As of {snapshot.as_of || 'latest available update'}</Text>
            </View>
            <Text style={styles.section}>Portfolio overview</Text>
            <Text style={styles.muted}>Your verified scheme-wise holdings and statements will appear here after data mapping is completed.</Text>
          </>
        ) : (
          <View style={styles.empty}>
            <Text style={styles.emptyTitle}>Portfolio not linked yet</Text>
            <Text style={styles.muted}>Your mobile login is active. Please contact RNK FINWEALTH to securely link your investment folios to this account.</Text>
          </View>
        )}
        <Text style={styles.disclaimer}>Portfolio information is for reference. Mutual fund investments are subject to market risks. Values may be delayed and are not guaranteed returns.</Text>
      </ScrollView>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1, backgroundColor: '#F5F8F6' },
  center: { flex: 1, backgroundColor: '#F5F8F6', alignItems: 'center', justifyContent: 'center', padding: 28 },
  login: { flex: 1, justifyContent: 'center', padding: 26 },
  logo: { width: 64, height: 64, borderRadius: 18, backgroundColor: '#0B3B32', alignItems: 'center', justifyContent: 'center', marginBottom: 18 },
  logoText: { color: '#fff', fontSize: 23, fontWeight: '800' },
  brand: { color: '#0B3B32', fontSize: 21, fontWeight: '800', letterSpacing: 0.5 },
  tagline: { color: '#61736D', marginTop: 5, marginBottom: 38 },
  heading: { fontSize: 25, color: '#152C26', fontWeight: '700', marginBottom: 8 },
  muted: { color: '#64756F', lineHeight: 21 },
  input: { backgroundColor: '#fff', borderWidth: 1, borderColor: '#DCE6E0', borderRadius: 12, padding: 16, fontSize: 18, marginTop: 22, marginBottom: 14 },
  button: { backgroundColor: '#08745B', padding: 16, borderRadius: 12, alignItems: 'center', marginTop: 4 },
  buttonText: { color: '#fff', fontSize: 16, fontWeight: '700' },
  link: { color: '#08745B', fontWeight: '700', paddingVertical: 14 },
  disclaimer: { color: '#7A8983', fontSize: 11, lineHeight: 17, marginTop: 34 },
  content: { padding: 22, paddingBottom: 40 },
  header: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center', marginBottom: 32 },
  greeting: { color: '#152C26', fontSize: 25, fontWeight: '800', marginBottom: 16 },
  hero: { backgroundColor: '#0B3B32', borderRadius: 20, padding: 22, marginBottom: 28 },
  heroLabel: { color: '#C7DED5', fontSize: 13 },
  heroValue: { color: '#fff', fontSize: 31, fontWeight: '800', marginVertical: 10 },
  gain: { color: '#D6F4E5', fontWeight: '700', marginVertical: 12 },
  section: { color: '#152C26', fontSize: 18, fontWeight: '700', marginBottom: 10 },
  empty: { backgroundColor: '#fff', borderRadius: 16, padding: 22, borderWidth: 1, borderColor: '#E1EAE5' },
  emptyTitle: { color: '#152C26', fontSize: 18, fontWeight: '700', marginBottom: 8 }
});
