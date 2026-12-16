
'use strict';
const fs=require('fs');const assert=require('assert/strict');const path=require('path');
const dir='docs/elementary_concepts';
const ids=['h1-prop','h1-fn','h1-absfn'];
const src=Object.fromEntries(ids.map(id=>[id,fs.readFileSync(path.join(dir,id+'.md'),'utf8')]));
const next={...src};
function change(id,from,to){
 const nl=next[id].includes('\r\n')?'\r\n':'\n';from=from.replace(/\n/g,nl);to=to.replace(/\n/g,nl);
 assert.equal(next[id].split(from).length - 1,1, id+' could not safely patch: '+from);next[id]=next[id].replace(from,()=>to);
}
change('h1-prop',
'호롱: 「제곱의 합이 일정할 때 일차식의 최댓값」을 구할 때 한 줄로 끝나요. 등호는 {x/a} = {y/b}일 때예요.\n규칙: (a² + b²)(x² + y²) ≥ (ax + by)²',
`호롱: 양변의 차를 계산하면 (a² + b²)(x² + y²) − (ax + by)² = (ay − bx)²이에요. 제곱은 0 이상이고, 등호는 ay = bx일 때 성립해요.
학생: 그러면 a나 b가 0이어도 이 조건을 쓸 수 있나요?
호롱: 네. a, b가 둘 다 0이면 어떤 x, y에서도 등호예요. a만 0이면 x = 0일 때, b만 0이면 y = 0일 때 등호예요.
호롱: a, b가 모두 0이 아닐 때만 ay = bx를 {x/a} = {y/b}로 나타낼 수 있어요.
규칙: (a² + b²)(x² + y²) ≥ (ax + by)², 등호 ⇔ ay = bx`);
change('h1-prop','풀이: 25 × 1 ≥ (3x + 4y)²이니 3x + 4y ≤ 5예요.\n채움: 최댓값 5',
`풀이: 25 × 1 ≥ (3x + 4y)²이니 3x + 4y ≤ 5예요. x = {3/5}, y = {4/5}이면 x² + y² = 1과 3y = 4x를 만족하고 3x + 4y = {9 + 16/5} = 5예요. 5에 실제로 도달하므로 최댓값은 5예요.
채움: 최댓값 5 (x = {3/5}, y = {4/5})`);
const patches=[
['채움: ~(x ≥ 5) → x < 5', ['반응 x < 5: 맞아요. 5는 원래 조건에 들어가므로 부정에는 포함되지 않아요.', '반응 x ≤ 5: x = 5를 대입해 봐요. 원래 조건과 이 보기가 둘 다 참이 되니 부정이 아니에요.', '반응 x > 5: 6은 여전히 x ≥ 5를 만족해요. 원래 조건이 참인 값을 제외해야 해요.']],
['채움: x ≠ 1 또는 y ≠ 2', ['반응 x ≠ 1 또는 y ≠ 2: 맞아요. 두 조건 중 하나라도 어긋나면 원래 문장은 거짓이에요.', '반응 x ≠ 1 그리고 y ≠ 2: x = 1, y = 3이면 원래 문장은 거짓인데 이 보기도 거짓이에요. 하나만 어긋나도 부정은 참이에요.', '반응 x = 1 또는 y = 2: 연결 말만 바꾸고 각각을 부정하지 않았어요. x = 1, y = 2에서 원래 문장과 이 보기가 모두 참이에요.']],
['채움: 대우: x² ≠ 1이면 x ≠ 1이다.', ['반응 x² ≠ 1이면 x ≠ 1이다.: 맞아요. 결론을 부정한 것을 가정으로, 가정을 부정한 것을 결론으로 써요.', '반응 x² = 1이면 x = 1이다.: 자리만 바꾼 역이에요. 대우는 자리도 바꾸고 둘 다 부정해야 해요.', '반응 x ≠ 1이면 x² ≠ 1이다.: 둘 다 부정했지만 자리를 바꾸지 않았어요. 이건 이(裏)예요.']]
];
for(const [marker,reactions] of patches) change('h1-prop',marker,[...reactions,marker].join('\n'));
change('h1-absfn',
`호롱: 절댓값 앞에 계수가 있으면 꺾이는 점마다 기울기가 그 계수의 2배만큼 바뀌어요. 구간마다 식을 풀어 기울기를 확인해요.
학생: y = |x| + 2|x − 3|라면 x < 0에서 −3, 0 < x < 3에서 −1, x > 3에서 3이네요.
호롱: 잘했어요. 기울기가 음수에서 양수로 바뀌는 x = 3에서 가장 작아서 최솟값은 3이에요.
규칙: 최솟값은 기울기의 부호가 바뀌는 꺾이는 점에서 나온다`,
`호롱: c|x − a|에서 x가 a를 지나면 이 항의 기울기는 −c에서 c로 바뀌어요. 여러 항이 있으면 구간마다 각 항의 기울기를 더해요.
학생: y = |x| + 2|x − 3|라면 x < 0에서 −3, 0 < x < 3에서 −1, x > 3에서 3이네요.
호롱: 잘했어요. 기울기가 음수에서 양수로 바뀌는 x = 3에서 가장 작아서 최솟값은 3이에요.
학생: 감소하다가 잠깐 평평해진 뒤 증가하면요?
호롱: 예를 들어 y = |x − 1| + |x − 4|에서 1 ≤ x ≤ 4이면 (x − 1) + (4 − x) = 3이에요. 그 전에는 감소하고 그 뒤에는 증가하므로, 1부터 4까지 모든 x에서 최솟값 3을 가져요.
규칙: 감소에서 증가로 바뀌는 점을 확인한다. 감소와 증가 사이에 기울기가 0인 구간이 있으면 그 구간 전체(양 끝 포함)에서 최솟값을 갖는다.`);
change('h1-absfn',
`## Step 6 함정 짚기: |x − a| = k는 근이 두 개
호롱: |x − 1| = 3이면 x와 1 사이의 거리가 3이에요. 오른쪽으로 3, 왼쪽으로 3이라 x = 4, x = −2 두 개예요.
학생: x − 1 = 3만 풀면 하나를 놓치는군요.
호롱: 네. 그리고 |x − 1| + |x − 5| = 4처럼 최솟값과 같으면 1 ≤ x ≤ 5의 모든 x가 근이라 실근이 무수히 많아요.`,
`## Step 6 함정 짚기: k의 부호에 따라 근의 개수가 달라져요
호롱: |x − 1| = 3이면 x와 1 사이의 거리가 3이에요. 오른쪽으로 3, 왼쪽으로 3이라 x = 4, x = −2 두 개예요.
학생: x − 1 = 3만 풀면 하나를 놓치는군요. 거리가 0이면 양쪽 두 점이 겹쳐서 x = 1 하나만 남겠네요.
호롱: 맞아요. 그리고 거리는 음수가 될 수 없으니 |x − 1| = −3의 해는 없어요.
규칙: |x − a| = k의 실근은 k > 0이면 x = a ± k로 2개, k = 0이면 x = a로 1개, k < 0이면 0개
호롱: 여러 절댓값을 더한 식은 따로 봐야 해요. |x − 1| + |x − 5| = 4처럼 수평인 최솟값 구간이 있으면 1 ≤ x ≤ 5의 모든 x가 근이라 실근이 무수히 많을 수도 있어요.`);
change('h1-fn',
`학생: {k/x − p} + q = (직선의 식)을 분모를 없애 풀면, x = p도 답으로 나올 수 있으니 꼭 빼야 하죠?
호롱: 좋은 질문이에요. 분모를 없앤 식에 x = p를 넣으면 0 = k가 되는데 k ≠ 0이라 x = p는 처음부터 해가 될 수 없어요. 표준형에서는 가짜 해가 생기지 않아요.
그림: plane:5,rat=1:0:0:a,lin=-1:2 | y = {1/x}와 직선 y = −x + 2는 한 점에서 만나요(접해요)
호롱: 대신 접할 때를 조심해요. 양변에 x − p를 곱해 만든 이차방정식의 판별식이 0이면 한 점에서만 만나요. 1학기의 판별식이 여기서 쓰여요.
규칙: 유리함수와 직선 → 이차방정식으로 바꿔 판별식 D로 교점의 개수`,
`학생: {k/x − p} + q = mx + n에서 분모를 없애도 x = p를 빼야 하죠?
호롱: 먼저 x ≠ p를 적어요. 그 조건에서만 두 식을 연립해 (x − p)(mx + n − q) = k로 바꿀 수 있어요. k ≠ 0이면 x = p에서 0 = k가 되어 이 식의 해가 될 수 없어요.
호롱: m ≠ 0이면 x²의 계수가 m인 이차방정식이에요. 이때는 판별식 D로 교점 수를 구해요. D = 0이면 아래 그림처럼 한 점에서 접해요.
그림: plane:5,rat=1:0:0:a,lin=-1:2 | y = {1/x}와 직선 y = −x + 2는 한 점에서 만나요(접해요)
학생: 직선이 y = 2처럼 가로로 그어져도 교점이 하나면 접한 건가요?
호롱: 아니에요. y = {1/x}와 y = 2를 연립하면 2x = 1이라 x = {1/2}에서 한 번 교차하지만 접하지 않아요. 일반적으로 m = 0이면 n ≠ q일 때 교점이 하나, n = q일 때 없어요(k ≠ 0).
호롱: 수직선 x = r은 직선 식에 넣기보다 정의역을 확인해요. r ≠ p이면 y = f(r)에서 하나, r = p이면 함수가 정의되지 않아 없어요.
호롱: 단, 약분되어 k = 0인 특수한 식은 y = q에서 x = p만 빠진 그래프예요. 이때는 판별식 대신 y = q와 먼저 비교하고, 교점 후보에서 x = p를 제외해요. 직선이 y = q 자체이면 빠진 점을 제외하고 무수히 많이 만나요.
규칙: k ≠ 0에서 기울기 m ≠ 0이면 판별식, 수평선이면 n = q인지, 수직선이면 r = p인지 확인. 약분된 경우 원래 제외값 x = p를 유지한다.`);
const positions=[1,2,0,2,1,0,0,2,1,2,0,1,1,0,2,0,1,2,2,1,0,2,0,1,1,2,0,1];
let at=0, changed=0;const before=[0,0,0,0], after=[0,0,0,0];
next['h1-fn']=next['h1-fn'].replace(/^보기: ([^\r\n]+)(\r?\n정답: )([^\r\n]+)$/gm,(m,b,sep,a)=>{
 const c=b.split(' | ');if(c[0]==='O'&&c[1]==='X')return m;
 const index=c.indexOf(a);assert(index>=0,m);
 before[index]++;const target=positions[at++];assert(target>=0&&target<c.length,m);
 if(index!==target){[c[index],c[target]]=[c[target],c[index]];changed++;}
 after[target]++;return '보기: '+c.join(' | ')+sep+a;
});
assert.equal(at,28);assert.deepEqual(before,[25,1,2,0]);assert.deepEqual(after,[9,10,9,0]);
for(const id of ids){assert.notEqual(src[id],next[id]);assert.equal((src[id].match(/^@tree /gm)||[]).length,(next[id].match(/^@tree /gm)||[]).length);assert.equal((src[id].match(/^물음:/gm)||[]).length,(next[id].match(/^물음:/gm)||[]).length);}
for(const id of ids) fs.writeFileSync(path.join(dir,id+'.md'),next[id],'utf8');
console.log({ids,changed,before,after,addedReactions:9});
