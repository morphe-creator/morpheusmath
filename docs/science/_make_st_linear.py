"""등속 s-t 직선. s=8t, t=0..4."""
import matplotlib.pyplot as plt

t = [0, 1, 2, 3, 4]
s = [0, 8, 16, 24, 32]
fig, ax = plt.subplots(figsize=(8, 4.8), dpi=140)
ax.plot(t, s, color='#5C6BC0', linewidth=2.6, marker='o', markersize=7)
ax.set_xlabel('t (s)', color='#1565C0')
ax.set_ylabel('s (m)', color='#1565C0')
ax.set_xticks(t)
ax.set_yticks(s)
ax.grid(True, color='#E0E0E0')
ax.spines['top'].set_visible(False)
ax.spines['right'].set_visible(False)
fig.tight_layout()
fig.savefig(
    r'C:\Users\janghwi\StudioProjects\morpheusmath\assets\science\practice\st_linear.png',
    bbox_inches='tight',
    facecolor='white',
)
print('ok')
