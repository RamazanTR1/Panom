import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, it } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  Bytes, collection, doc, getDoc, getDocs, orderBy, query,
  serverTimestamp, setDoc, updateDoc, writeBatch,
} from 'firebase/firestore';

let env;
const bytes = (n = 10) => Bytes.fromUint8Array(new Uint8Array(n));

const ad = (ownerId, extra = {}) => ({
  ownerId,
  ownerName: 'Elif Yılmaz',
  title: 'Az kullanılmış bisiklet',
  category: 'Spor & Hobi',
  description: 'Temiz kullanılmış, bakımı yeni yapılmış bisiklet.',
  location: 'Kadıköy',
  price: '4.500 TL',
  cover: bytes(),
  photoCount: 2,
  createdAt: serverTimestamp(),
  updatedAt: serverTimestamp(),
  ...extra,
});

const as = (uid) => env.authenticatedContext(uid).firestore();

// Uygulamanın yaptığı toplu yazımın aynısı.
function createAd(db, id, data, photos = 2) {
  const batch = writeBatch(db);
  batch.set(doc(db, 'ads', id), data);
  for (let i = 0; i < photos; i++) {
    batch.set(doc(db, 'ads', id, 'photos', `${i}`), { data: bytes() });
  }
  return batch.commit();
}

function deleteAd(db, id) {
  const batch = writeBatch(db);
  for (let i = 0; i < 8; i++) batch.delete(doc(db, 'ads', id, 'photos', `${i}`));
  batch.delete(doc(db, 'ads', id));
  return batch.commit();
}

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-panom',
    firestore: { rules: readFileSync('../firestore.rules', 'utf8') },
  });
});
after(() => env.cleanup());
beforeEach(async () => {
  await env.clearFirestore();
  await createAd(as('ayse'), 'a1', ad('ayse'));
});

describe('okuma', () => {
  it('her üye ilanları ve fotoğrafları görür', async () => {
    const db = as('mehmet');
    await assertSucceeds(
      getDocs(query(collection(db, 'ads'), orderBy('createdAt', 'desc'))));
    await assertSucceeds(getDoc(doc(db, 'ads', 'a1', 'photos', '0')));
  });
  it('giriş yapmamış kişi okuyamaz', async () => {
    const db = env.unauthenticatedContext().firestore();
    await assertFails(getDoc(doc(db, 'ads', 'a1')));
  });
});

describe('oluşturma', () => {
  it('8 fotoğraflı ilan açılabilir', () =>
    assertSucceeds(
      createAd(as('ayse'), 'a2', ad('ayse', { photoCount: 8 }), 8)));
  it('başkası adına ilan açılamaz', () =>
    assertFails(createAd(as('mehmet'), 'a3', ad('ayse'))));
  it('geçersiz kategori, kısa başlık ve ek alan reddedilir', async () => {
    const db = as('ayse');
    await assertFails(createAd(db, 'x1', ad('ayse', { category: 'Silah' })));
    await assertFails(createAd(db, 'x2', ad('ayse', { title: 'abc' })));
    await assertFails(createAd(db, 'x3', ad('ayse', { featured: true })));
  });
});

describe('değiştirme ve silme', () => {
  const edit = { title: 'Yeni başlık', updatedAt: serverTimestamp() };

  it('sahibi düzenler', () =>
    assertSucceeds(updateDoc(doc(as('ayse'), 'ads', 'a1'), edit)));
  it('başkası düzenleyemez', () =>
    assertFails(updateDoc(doc(as('mehmet'), 'ads', 'a1'), edit)));
  it('sahiplik devredilemez', () =>
    assertFails(updateDoc(doc(as('ayse'), 'ads', 'a1'), {
      ownerId: 'mehmet', updatedAt: serverTimestamp(),
    })));
  it('başkası fotoğraf yazamaz', () =>
    assertFails(setDoc(doc(as('mehmet'), 'ads', 'a1', 'photos', '0'),
      { data: bytes() })));
  it('başkası silemez', () => assertFails(deleteAd(as('mehmet'), 'a1')));
  it('sahibi fotoğraflarıyla birlikte siler', () =>
    assertSucceeds(deleteAd(as('ayse'), 'a1')));
});

describe('profil', () => {
  const profile = { name: 'Elif', createdAt: serverTimestamp() };
  it('yalnızca kendi profilini yazar', async () => {
    await assertSucceeds(setDoc(doc(as('ayse'), 'users', 'ayse'), profile));
    await assertFails(setDoc(doc(as('mehmet'), 'users', 'ayse'), profile));
  });
  it('e-posta gibi ek alan yazılamaz', () =>
    assertFails(setDoc(doc(as('ayse'), 'users', 'ayse'),
      { ...profile, email: 'a@b.co' })));
});
