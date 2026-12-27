"""Start a ten-minute graphical exercise and collect process statistics."""
import psutil,subprocess,json,statistics as stats,math,os
from pathlib import Path
report=Path('reports')
p=subprocess.Popen(['godot','--audio-driver','Dummy','--disable-vsync','--resolution','960x540','--script','tests/benchmark.gd'])
proc=psutil.Process(p.pid)
samples=[]
while p.poll() is None:
    try:
        cpu=proc.cpu_percent(interval=2)
        samples.append([cpu,proc.memory_info().rss,psutil.virtual_memory().used])
    except psutil.NoSuchProcess:break
assert p.wait()==0
r=json.loads((report/'stability_samples.json').read_text())
ms,zone,draw,obj,mem=zip(*r['samples'])
cpu,rss,sysmem=zip(*samples)
tail=sorted(ms,reverse=True)[:math.ceil(len(ms)*.01)]
result=dict(auto_exposure=True,preset='Low',display=r['resolution'],render_scale=0.5,renderer='Vulkan Forward+ / Mesa llvmpipe',elapsed_seconds=r['seconds'],frames=len(ms),mean_fps=1000/stats.mean(ms),mean_frame_ms=stats.mean(ms),one_percent_low_fps=1000/stats.mean(tail) if len(ms)>=100 else 'unavailable',average_draw_calls=stats.mean(draw),average_visible_objects=stats.mean(obj),godot_static_peak_bytes=max(mem),process_rss_peak_bytes=max(rss),system_used_peak_bytes=max(sysmem),process_mean_cpu_percent=stats.mean(cpu),cpu_note='100 percent equals one CPU. OS samples include engine startup and shutdown.',gpu_utilization='unavailable',dedicated_vram='unavailable')
(report/'benchmark_report.json').write_text(json.dumps(result,indent=2)+'\n')
print(result)
