module [
    blogPostPageHtml!,
]

import Posts.Post

blogPostPageHtml! : Str => Str
blogPostPageHtml! = |postSlug|
    when postSlug is
        "so-what-is-a-batch-scheduler-anyway" -> Posts.Post.renderPostPage!("So, What Is a Batch Scheduler Anyway? - Blog", "blog", batchContentHtml)
        _ -> Posts.Post.renderPostPage!("Post Not Found - Blog", "blog", Posts.Post.notFoundPostContentHtml)

batchContentHtml =
"""
<div class="max-w-4xl mx-auto">
    <!-- Post Header -->
    <div class="mb-8">
        <div class="flex items-center space-x-2 text-sm text-base-content/60 mb-4">
            <span>November 30, 2026</span>
            <span>•</span>
            <span>13 min read</span>
            <span>•</span>
            <span>by Matt Boisvert</span>
            <span>•</span>
            <div class="flex space-x-1">
                <span class="badge badge-primary badge-sm">EDA</span>
                <span class="badge badge-accent badge-sm">infrastructure</span>
            </div>
        </div>
        <h1 class="text-4xl font-bold text-primary mb-4">So, What Is a Batch Scheduler Anyway?</h1>
        <p class="text-xl text-base-content/80 leading-relaxed">
            Batch schedulers are the right tool for some workloads, but the wrong default for the interactive dev loop.
        </p>
    </div>

    <!-- Post Content -->
    <article class="prose prose-lg max-w-none">

        <p class="text-xl font-semibold leading-snug">
            You submit a ten-second lint run on source files you haven't modified since the last time you linted them. It waits in line, then runs again anyway.
        </p>

        <!-- TODO: this scene is a hypothetical. If you have a real example (a job you resubmitted with unchanged sources, and how long it ran and queued), swap it in here, and reuse the
             numbers for the "X" cost TODO later in the post. -->

        <br>
        <p>
            If you've worked in HPC, ML model training, or chip design, you are very familiar with this flow: write a job, submit it to a batch scheduler like
            <a href="https://slurm.schedmd.com/documentation.html" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">Slurm</a> or
            IBM's
            <a href="https://www.ibm.com/docs/en/spectrum-lsf/10.1.0?topic=overview-lsf-introduction" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">LSF</a>,
            and wait your turn. For a six-hour regression, this makes sense. As a default compute mechanism, it is a strange paradigm.
        </p>
        <br>
        <p>
            This post is about what batch schedulers are built for, what they are not great at, and why the interactive
            dev loop (increasingly with agents in it) wants something else, ideally without giving up the scheduler underneath.
        </p>

        <!-- TODO: optional aside. "I am more familiar with LSF, so if any of my comments would be solved by 'just switch to Slurm or X', forgive me!" -->

        <h2 class="text-2xl font-bold text-primary mt-8 mb-4">Why Do We Need Schedulers at All?</h2>

        <p>
            If you've built or run web services, your first instinct for spreading work across machines probably doesn't involve a scheduler. You put
            work on a queue (or behind a <a href="https://en.wikipedia.org/wiki/Load_balancing_(computing)" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">load balancer</a>), run <a href="https://learn.microsoft.com/azure/architecture/patterns/competing-consumers" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">a pool of identical workers</a>, and let each one take the next item. That design is simple,
            scales by adding workers, and powers a huge amount of production software.
        </p>
        <br>
        <p>
            It works because the work is interchangeable. Requests are small and similar, every worker can handle any of them, and a bad assignment
            costs milliseconds. "Scheduling" reduces to picking any free worker.
        </p>

        <div class="bg-base-200 rounded-lg p-6 my-6">
<svg viewBox="0 0 640 210" class="w-full h-auto text-base-content" role="img" aria-label="Two panels. On the left, a queue of identical jobs feeds a pool of identical workers: any worker can take any job. On the right, a queue of differently shaped jobs goes through a scheduler that matches each job to a differently shaped machine: licensed, GPU, many cores, or small.">
<defs><marker id="arr2" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse"><path d="M0 0L10 5L0 10z" fill="currentColor" fill-opacity="0.6"/></marker></defs>
<line x1="320" y1="10" x2="320" y2="200" stroke="currentColor" stroke-opacity="0.15"/>
<text x="10" y="20" font-size="13" font-weight="600" fill="currentColor">Interchangeable work</text>
<text x="10" y="38" font-size="11" fill="currentColor" fill-opacity="0.7">any worker can take any job</text>
<rect x="10" y="50" width="20" height="20" rx="4" fill="#64748b"/>
<rect x="36" y="50" width="20" height="20" rx="4" fill="#64748b"/>
<rect x="62" y="50" width="20" height="20" rx="4" fill="#64748b"/>
<rect x="88" y="50" width="20" height="20" rx="4" fill="#64748b"/>
<rect x="114" y="50" width="20" height="20" rx="4" fill="#64748b"/>
<rect x="140" y="50" width="20" height="20" rx="4" fill="#64748b"/>
<line x1="88" y1="75" x2="88" y2="139" stroke="currentColor" stroke-opacity="0.6" marker-end="url(#arr2)"/>
<text x="100" y="112" font-size="11" fill="currentColor" fill-opacity="0.8">take the next job</text>
<rect x="10" y="140" width="34" height="34" rx="6" fill="none" stroke="currentColor" stroke-opacity="0.6"/>
<rect x="19" y="149" width="16" height="16" rx="3" fill="#64748b"/>
<rect x="80" y="140" width="34" height="34" rx="6" fill="none" stroke="currentColor" stroke-opacity="0.6"/>
<rect x="89" y="149" width="16" height="16" rx="3" fill="#64748b"/>
<rect x="150" y="140" width="34" height="34" rx="6" fill="none" stroke="currentColor" stroke-opacity="0.6"/>
<rect x="159" y="149" width="16" height="16" rx="3" fill="#64748b"/>
<rect x="220" y="140" width="34" height="34" rx="6" fill="none" stroke="currentColor" stroke-opacity="0.6"/>
<rect x="229" y="149" width="16" height="16" rx="3" fill="#64748b"/>
<text x="10" y="192" font-size="11" fill="currentColor" fill-opacity="0.7">identical workers</text>
<text x="340" y="20" font-size="13" font-weight="600" fill="currentColor">Differently shaped work</text>
<text x="340" y="38" font-size="11" fill="currentColor" fill-opacity="0.7">each job needs the right machine</text>
<rect x="340" y="50" width="20" height="20" rx="4" fill="#b91c1c"/>
<rect x="366" y="50" width="20" height="20" rx="4" fill="#1d4ed8"/>
<rect x="392" y="50" width="20" height="20" rx="4" fill="#0f766e"/>
<rect x="418" y="50" width="20" height="20" rx="4" fill="#d97706"/>
<rect x="444" y="50" width="20" height="20" rx="4" fill="#b91c1c"/>
<rect x="470" y="50" width="20" height="20" rx="4" fill="#0f766e"/>
<line x1="418" y1="75" x2="418" y2="91" stroke="currentColor" stroke-opacity="0.6" marker-end="url(#arr2)"/>
<rect x="340" y="92" width="156" height="30" rx="6" fill="none" stroke="currentColor" stroke-opacity="0.6"/>
<text x="418" y="112" font-size="12" text-anchor="middle" fill="currentColor">scheduler</text>
<line x1="418" y1="127" x2="418" y2="139" stroke="currentColor" stroke-opacity="0.6" marker-end="url(#arr2)"/>
<rect x="340" y="140" width="34" height="34" rx="6" fill="#b91c1c" fill-opacity="0.25" stroke="#b91c1c" stroke-width="2"/>
<text x="357" y="190" font-size="10" text-anchor="middle" fill="currentColor" fill-opacity="0.8">licensed</text>
<rect x="410" y="140" width="34" height="34" rx="6" fill="#1d4ed8" fill-opacity="0.25" stroke="#1d4ed8" stroke-width="2"/>
<text x="427" y="190" font-size="10" text-anchor="middle" fill="currentColor" fill-opacity="0.8">GPU</text>
<rect x="480" y="140" width="34" height="34" rx="6" fill="#0f766e" fill-opacity="0.25" stroke="#0f766e" stroke-width="2"/>
<text x="497" y="190" font-size="10" text-anchor="middle" fill="currentColor" fill-opacity="0.8">many cores</text>
<rect x="550" y="140" width="34" height="34" rx="6" fill="#d97706" fill-opacity="0.25" stroke="#d97706" stroke-width="2"/>
<text x="567" y="190" font-size="10" text-anchor="middle" fill="currentColor" fill-opacity="0.8">small</text>
</svg>
            <p class="text-sm text-base-content/60 mt-4 italic text-center">
                A queue and identical workers is enough when any worker can take any job. When jobs are shaped differently, something has to match each job to the right machine.
            </p>
        </div>

        <p>
            Suppose one job needs 3 <a href="https://en.wikipedia.org/wiki/Design_flow_(EDA)" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">EDA tool</a> <a href="https://newsletter.semianalysis.com/p/eda-market-primer" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">licenses</a> and a lot of memory, another needs 10 GPUs, another runs for six hours, and several
            teams are competing for the same machines. Handing the next item to whichever worker is free no longer works: it might not have the memory,
            or the licenses might not be available. (An EDA license is a token that a tool checks out from a license server when it starts and returns when it finishes. They are expensive, so companies buy a limited number of them.)
        </p>
        <br>
        <p>
            The natural fix is to stretch the design. You could run one pool of workers per job type: a high-memory pool, a GPU pool, a licensed pool,
            each with its own queue. Or you could keep one pool and parametrize the workers, so each advertises what it has (memory, GPUs, licenses),
            each job states what it needs, and the queue only hands a job to a worker that matches. <a href="https://github.com/bazelbuild/remote-apis" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">Remote execution backends for build systems</a> do a
            version of this, routing actions to worker pools by <a href="https://github.com/bazelbuild/remote-apis/blob/main/build/bazel/remote/execution/v2/remote_execution.proto" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">platform properties</a>.
        </p>
        <br>
        <p>
            This gets you surprisingly far, but you end up rebuilding a scheduler piece by piece. Well, what if some jobs are more urgent than
            others? Add in a concept of priorities! What if one team keeps crowding out everyone else? Just add fair-share (and a way to keep low-priority
            jobs from starving)! What if an urgent job arrives when everything is busy? That's what preemption is for!
            The list goes on and on...
        </p>
        <br>
        <p>
            Your <a href="https://en.wikipedia.org/wiki/Scheduling_(computing)" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">operating system</a> solves a similar version of this on a single machine. It has more runnable threads than CPU cores, and it doesn't give each
            kind of thread its own queue and hope for the best. Its scheduler decides which thread runs on which core, for how long, and what gets
            bumped when something more important shows up, balancing throughput, fairness, and responsiveness. Distributed work needs the same kind of decision-maker. That, more or less, is how I think of a scheduler: it decides which job goes on which machine, in what order, and what happens when
            there isn't enough to go around.
        </p>

        <div class="bg-base-200 rounded-lg p-6 my-6">
<svg viewBox="0 0 640 282" class="w-full h-auto text-base-content" role="img" aria-label="Two panels showing the same structure at two scales: a queue of work, a scheduler, and a set of resources. On the left, runnable threads are scheduled onto CPU cores. On the right, pending jobs are scheduled onto machines. Below each panel are three differences: switching cost, preemption, and the scheduler's view of state.">
<defs><marker id="arr" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse"><path d="M0 0L10 5L0 10z" fill="currentColor" fill-opacity="0.6"/></marker></defs>
<line x1="320" y1="10" x2="320" y2="272" stroke="currentColor" stroke-opacity="0.15"/>
<text x="10" y="20" font-size="13" font-weight="600" fill="currentColor">On one machine: the OS scheduler</text>
<text x="10" y="44" font-size="11" fill="currentColor" fill-opacity="0.7">runnable threads</text>
<rect x="10" y="50" width="20" height="20" rx="4" fill="#b91c1c"/>
<rect x="36" y="50" width="20" height="20" rx="4" fill="#1d4ed8"/>
<rect x="62" y="50" width="20" height="20" rx="4" fill="#0f766e"/>
<rect x="88" y="50" width="20" height="20" rx="4" fill="#d97706"/>
<rect x="114" y="50" width="20" height="20" rx="4" fill="#b91c1c"/>
<rect x="140" y="50" width="20" height="20" rx="4" fill="#0f766e"/>
<line x1="88" y1="75" x2="88" y2="91" stroke="currentColor" stroke-opacity="0.6" marker-end="url(#arr)"/>
<rect x="10" y="92" width="156" height="30" rx="6" fill="none" stroke="currentColor" stroke-opacity="0.6"/>
<text x="88" y="112" font-size="12" text-anchor="middle" fill="currentColor">scheduler</text>
<line x1="88" y1="127" x2="88" y2="139" stroke="currentColor" stroke-opacity="0.6" marker-end="url(#arr)"/>
<rect x="10" y="140" width="34" height="34" rx="6" fill="#1d4ed8"/>
<rect x="50" y="140" width="34" height="34" rx="6" fill="#b91c1c"/>
<rect x="90" y="140" width="34" height="34" rx="6" fill="#9ca3af" fill-opacity="0.35"/>
<rect x="130" y="140" width="34" height="34" rx="6" fill="#0f766e"/>
<text x="10" y="192" font-size="11" fill="currentColor" fill-opacity="0.7">CPU cores</text>
<text x="10" y="220" font-size="12" font-weight="600" fill="currentColor">Switching</text>
<text x="90" y="220" font-size="12" fill="currentColor">microseconds</text>
<text x="10" y="242" font-size="12" font-weight="600" fill="currentColor">Preemption</text>
<text x="90" y="242" font-size="12" fill="currentColor">pause, resume later</text>
<text x="10" y="264" font-size="12" font-weight="600" fill="currentColor">View</text>
<text x="90" y="264" font-size="12" fill="currentColor">one machine's state</text>
<text x="340" y="20" font-size="13" font-weight="600" fill="currentColor">Across a fleet: a distributed scheduler</text>
<text x="340" y="44" font-size="11" fill="currentColor" fill-opacity="0.7">pending jobs</text>
<rect x="340" y="50" width="20" height="20" rx="4" fill="#b91c1c"/>
<rect x="366" y="50" width="20" height="20" rx="4" fill="#1d4ed8"/>
<rect x="392" y="50" width="20" height="20" rx="4" fill="#0f766e"/>
<rect x="418" y="50" width="20" height="20" rx="4" fill="#d97706"/>
<rect x="444" y="50" width="20" height="20" rx="4" fill="#b91c1c"/>
<rect x="470" y="50" width="20" height="20" rx="4" fill="#0f766e"/>
<line x1="418" y1="75" x2="418" y2="91" stroke="currentColor" stroke-opacity="0.6" marker-end="url(#arr)"/>
<rect x="340" y="92" width="156" height="30" rx="6" fill="none" stroke="currentColor" stroke-opacity="0.6"/>
<text x="418" y="112" font-size="12" text-anchor="middle" fill="currentColor">scheduler</text>
<line x1="418" y1="127" x2="418" y2="139" stroke="currentColor" stroke-opacity="0.6" marker-end="url(#arr)"/>
<rect x="340" y="140" width="34" height="34" rx="6" fill="none" stroke="currentColor" stroke-opacity="0.6"/>
<rect x="345" y="145" width="11" height="11" rx="2" fill="#b91c1c"/>
<rect x="358" y="145" width="11" height="11" rx="2" fill="#d97706"/>
<rect x="345" y="158" width="11" height="11" rx="2" fill="#1d4ed8"/>
<rect x="358" y="158" width="11" height="11" rx="2" fill="#9ca3af" fill-opacity="0.35"/>
<rect x="380" y="140" width="34" height="34" rx="6" fill="none" stroke="currentColor" stroke-opacity="0.6"/>
<rect x="385" y="145" width="11" height="11" rx="2" fill="#0f766e"/>
<rect x="398" y="145" width="11" height="11" rx="2" fill="#0f766e"/>
<rect x="385" y="158" width="11" height="11" rx="2" fill="#9ca3af" fill-opacity="0.35"/>
<rect x="398" y="158" width="11" height="11" rx="2" fill="#b91c1c"/>
<rect x="420" y="140" width="34" height="34" rx="6" fill="none" stroke="currentColor" stroke-opacity="0.6"/>
<rect x="425" y="145" width="11" height="11" rx="2" fill="#b91c1c"/>
<rect x="438" y="145" width="11" height="11" rx="2" fill="#d97706"/>
<rect x="425" y="158" width="11" height="11" rx="2" fill="#1d4ed8"/>
<rect x="438" y="158" width="11" height="11" rx="2" fill="#9ca3af" fill-opacity="0.35"/>
<rect x="460" y="140" width="34" height="34" rx="6" fill="none" stroke="currentColor" stroke-opacity="0.6"/>
<rect x="465" y="145" width="11" height="11" rx="2" fill="#0f766e"/>
<rect x="478" y="145" width="11" height="11" rx="2" fill="#0f766e"/>
<rect x="465" y="158" width="11" height="11" rx="2" fill="#9ca3af" fill-opacity="0.35"/>
<rect x="478" y="158" width="11" height="11" rx="2" fill="#b91c1c"/>
<text x="340" y="192" font-size="11" fill="currentColor" fill-opacity="0.7">machines (cores, memory, GPUs, licenses)</text>
<text x="340" y="220" font-size="12" font-weight="600" fill="currentColor">Starting</text>
<text x="420" y="220" font-size="12" fill="currentColor">seconds or more</text>
<text x="340" y="242" font-size="12" font-weight="600" fill="currentColor">Preemption</text>
<text x="420" y="242" font-size="12" fill="currentColor">suspend, or kill and requeue</text>
<text x="340" y="264" font-size="12" font-weight="600" fill="currentColor">View</text>
<text x="420" y="264" font-size="12" fill="currentColor">polled over a network</text>
</svg>
            <p class="text-sm text-base-content/60 mt-4 italic text-center">
                The same problem at two scales: a queue of work, a scheduler, and a set of resources. What changes is the cost of moving work, preempting it, and coordinating the machines.
            </p>
        </div>

        <p>
            Some things change at fleet scale:
        </p>

        <div class="bg-base-200 rounded-lg p-5 my-6">
            <ul class="space-y-3">
                <li class="flex items-start"><span class="text-primary mr-3 mt-1">•</span><span>
                    <strong>Moving work is slow.</strong> Starting a job means getting its binaries and data onto a machine, which takes seconds or minutes, not microseconds.
                </span></li>
                <li class="flex items-start"><span class="text-primary mr-3 mt-1">•</span><span>
                    <strong>Preemption is costly.</strong> An OS pauses a thread, but a cluster scheduler often has to kill a bumped job and requeue it (LSF can suspend it, but it still holds its memory).
                </span></li>
                <li class="flex items-start"><span class="text-primary mr-3 mt-1">•</span><span>
                    <strong>Coordination is really expensive.</strong> Instead of workers pulling from a common queue, the scheduler tracks every machine, like an OS tracks its cores but over a network. In LSF, that is the <a href="https://www.ibm.com/docs/en/SSWRJV_10.1.0/lsf_command_ref/lim.8.html" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">LIM</a> daemon on every host.
                </span></li>
            </ul>
        </div>


        <h2 class="text-2xl font-bold text-primary mt-8 mb-4">What Batch Schedulers Are Built For</h2>

        <p>
            Batch schedulers like LSF and Slurm are the classic answer to this problem: you describe each job by what it needs, submit it to a queue,
            and the scheduler runs it when those resources free up. LSF, being more than 30 years old (<a href="/static/images/lsf_xlsadmin.png" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">wow!</a>), was built for coarse-grained,
            long-running jobs like EDA regressions and scientific simulations, scheduled onto vertically-scaled machines with hyperspecific
            requirements (CPU cores, memory, GPUs, software licenses). They are perfect for that: the scheduler turns each job's requirements into a
            set of properties and uses <a href="https://en.wikipedia.org/wiki/Slurm_Workload_Manager" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">complex algorithms</a> to maximize job throughput and machine load.
        </p>

        <div class="bg-base-200 rounded-lg p-5 my-6 border-l-4 border-primary">
            <p class="text-xs text-base-content/50 mb-2 font-mono">Aside</p>
            <p class="text-base">
            Thankfully, this setup isn't tied to a particular data center. The fleet can be on-prem or in the cloud:
            <a href="https://aws.amazon.com/solutions/semiconductor-electronics/electronic-design-automation/" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">EDA workloads run on AWS</a> and other clouds,
            with the same batch schedulers doing the scheduling and elastic nodes added on demand. AWS's reference architectures for chip design use
            <a href="https://aws.amazon.com/blogs/industries/eda-scale-with-fsx-for-netapp-ontap-and-ibm-lsf" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">LSF</a> or
            <a href="https://aws.amazon.com/blogs/hpc/create-a-slurm-cluster-for-semiconductor-design-with-aws-parallelcluster" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">Slurm</a> for exactly this.
        
            </p>
        </div>

        <p>
            You could imagine a data center running LSF or Slurm as a fleet of high-cardinality nodes: a "dark red" node running a job that needs EDA
            tool licenses and high memory, a "dark blue" node running one that needs GPUs, and so on. If you zoom out, you would see a constantly
            changing color partitioning, with each job uniquely shaped and sized.
        </p>

        <div class="bg-base-200 rounded-lg p-6 my-6">
<svg viewBox="0 0 640 240" class="w-full h-auto text-base-content" role="img" aria-label="Two snapshots of the same 32-node cluster, with each node colored by the shape of the job it is running. The coloring is different in each snapshot.">
<text x="20" y="22" font-size="13" font-weight="600" fill="currentColor">10:00</text>
<rect x="20" y="34" width="28" height="28" rx="5" fill="#d97706"/>
<rect x="54" y="34" width="28" height="28" rx="5" fill="#1d4ed8"/>
<rect x="88" y="34" width="28" height="28" rx="5" fill="#9ca3af" fill-opacity="0.35"/>
<rect x="122" y="34" width="28" height="28" rx="5" fill="#b91c1c"/>
<rect x="156" y="34" width="28" height="28" rx="5" fill="#b91c1c"/>
<rect x="190" y="34" width="28" height="28" rx="5" fill="#1d4ed8"/>
<rect x="224" y="34" width="28" height="28" rx="5" fill="#d97706"/>
<rect x="258" y="34" width="28" height="28" rx="5" fill="#b91c1c"/>
<rect x="20" y="68" width="28" height="28" rx="5" fill="#0f766e"/>
<rect x="54" y="68" width="28" height="28" rx="5" fill="#b91c1c"/>
<rect x="88" y="68" width="28" height="28" rx="5" fill="#1d4ed8"/>
<rect x="122" y="68" width="28" height="28" rx="5" fill="#9ca3af" fill-opacity="0.35"/>
<rect x="156" y="68" width="28" height="28" rx="5" fill="#9ca3af" fill-opacity="0.35"/>
<rect x="190" y="68" width="28" height="28" rx="5" fill="#b91c1c"/>
<rect x="224" y="68" width="28" height="28" rx="5" fill="#0f766e"/>
<rect x="258" y="68" width="28" height="28" rx="5" fill="#1d4ed8"/>
<rect x="20" y="102" width="28" height="28" rx="5" fill="#9ca3af" fill-opacity="0.35"/>
<rect x="54" y="102" width="28" height="28" rx="5" fill="#b91c1c"/>
<rect x="88" y="102" width="28" height="28" rx="5" fill="#1d4ed8"/>
<rect x="122" y="102" width="28" height="28" rx="5" fill="#0f766e"/>
<rect x="156" y="102" width="28" height="28" rx="5" fill="#b91c1c"/>
<rect x="190" y="102" width="28" height="28" rx="5" fill="#9ca3af" fill-opacity="0.35"/>
<rect x="224" y="102" width="28" height="28" rx="5" fill="#b91c1c"/>
<rect x="258" y="102" width="28" height="28" rx="5" fill="#0f766e"/>
<rect x="20" y="136" width="28" height="28" rx="5" fill="#b91c1c"/>
<rect x="54" y="136" width="28" height="28" rx="5" fill="#1d4ed8"/>
<rect x="88" y="136" width="28" height="28" rx="5" fill="#d97706"/>
<rect x="122" y="136" width="28" height="28" rx="5" fill="#9ca3af" fill-opacity="0.35"/>
<rect x="156" y="136" width="28" height="28" rx="5" fill="#1d4ed8"/>
<rect x="190" y="136" width="28" height="28" rx="5" fill="#1d4ed8"/>
<rect x="224" y="136" width="28" height="28" rx="5" fill="#d97706"/>
<rect x="258" y="136" width="28" height="28" rx="5" fill="#0f766e"/>
<text x="340" y="22" font-size="13" font-weight="600" fill="currentColor">10:05</text>
<rect x="340" y="34" width="28" height="28" rx="5" fill="#0f766e"/>
<rect x="374" y="34" width="28" height="28" rx="5" fill="#9ca3af" fill-opacity="0.35"/>
<rect x="408" y="34" width="28" height="28" rx="5" fill="#9ca3af" fill-opacity="0.35"/>
<rect x="442" y="34" width="28" height="28" rx="5" fill="#d97706"/>
<rect x="476" y="34" width="28" height="28" rx="5" fill="#9ca3af" fill-opacity="0.35"/>
<rect x="510" y="34" width="28" height="28" rx="5" fill="#0f766e"/>
<rect x="544" y="34" width="28" height="28" rx="5" fill="#9ca3af" fill-opacity="0.35"/>
<rect x="578" y="34" width="28" height="28" rx="5" fill="#0f766e"/>
<rect x="340" y="68" width="28" height="28" rx="5" fill="#0f766e"/>
<rect x="374" y="68" width="28" height="28" rx="5" fill="#b91c1c"/>
<rect x="408" y="68" width="28" height="28" rx="5" fill="#b91c1c"/>
<rect x="442" y="68" width="28" height="28" rx="5" fill="#d97706"/>
<rect x="476" y="68" width="28" height="28" rx="5" fill="#9ca3af" fill-opacity="0.35"/>
<rect x="510" y="68" width="28" height="28" rx="5" fill="#b91c1c"/>
<rect x="544" y="68" width="28" height="28" rx="5" fill="#1d4ed8"/>
<rect x="578" y="68" width="28" height="28" rx="5" fill="#0f766e"/>
<rect x="340" y="102" width="28" height="28" rx="5" fill="#0f766e"/>
<rect x="374" y="102" width="28" height="28" rx="5" fill="#b91c1c"/>
<rect x="408" y="102" width="28" height="28" rx="5" fill="#9ca3af" fill-opacity="0.35"/>
<rect x="442" y="102" width="28" height="28" rx="5" fill="#9ca3af" fill-opacity="0.35"/>
<rect x="476" y="102" width="28" height="28" rx="5" fill="#9ca3af" fill-opacity="0.35"/>
<rect x="510" y="102" width="28" height="28" rx="5" fill="#b91c1c"/>
<rect x="544" y="102" width="28" height="28" rx="5" fill="#d97706"/>
<rect x="578" y="102" width="28" height="28" rx="5" fill="#9ca3af" fill-opacity="0.35"/>
<rect x="340" y="136" width="28" height="28" rx="5" fill="#1d4ed8"/>
<rect x="374" y="136" width="28" height="28" rx="5" fill="#d97706"/>
<rect x="408" y="136" width="28" height="28" rx="5" fill="#b91c1c"/>
<rect x="442" y="136" width="28" height="28" rx="5" fill="#1d4ed8"/>
<rect x="476" y="136" width="28" height="28" rx="5" fill="#1d4ed8"/>
<rect x="510" y="136" width="28" height="28" rx="5" fill="#1d4ed8"/>
<rect x="544" y="136" width="28" height="28" rx="5" fill="#b91c1c"/>
<rect x="578" y="136" width="28" height="28" rx="5" fill="#9ca3af" fill-opacity="0.35"/>
<text x="303" y="104" font-size="20" fill="currentColor" text-anchor="middle" opacity="0.6">→</text>
<rect x="20" y="179" width="14" height="14" rx="3" fill="#b91c1c"/>
<text x="42" y="190" font-size="12" fill="currentColor">3 EDA tool licenses + high memory</text>
<rect x="262" y="179" width="14" height="14" rx="3" fill="#1d4ed8"/>
<text x="284" y="190" font-size="12" fill="currentColor">10 GPUs + high memory</text>
<rect x="452" y="179" width="14" height="14" rx="3" fill="#0f766e"/>
<text x="474" y="190" font-size="12" fill="currentColor">64-core simulation</text>
<rect x="20" y="203" width="14" height="14" rx="3" fill="#d97706"/>
<text x="42" y="214" font-size="12" fill="currentColor">small / short job</text>
<rect x="250" y="203" width="14" height="14" rx="3" fill="#9ca3af" fill-opacity="0.35"/>
<text x="272" y="214" font-size="12" fill="currentColor">idle</text>
</svg>
            <p class="text-sm text-base-content/60 mt-4 italic text-center">
                The same 32-node cluster, five minutes apart. Each square is a node, colored by the shape of the job it is running. The scheduler is continuously repacking a fleet of uniquely shaped jobs.
            </p>
        </div>

        <p>
            This is perfect if you:
        </p>

        <div class="bg-base-200 rounded-lg p-5 my-6">
            <ul class="space-y-3">
                <li class="flex items-start"><span class="text-primary mr-3 mt-1">•</span><span>
                    Truly take advantage of the complex scheduling capabilities being provided: each job correctly identifies <a href="https://www.ibm.com/support/knowledgecenter/SSWRJV_10.1.0/lsf_admin/res_req_strings_about.html" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">what it needs</a> and with what <a href="https://slurm.schedmd.com/priority_multifactor.html" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">priority</a>. The scheduler is only as good as those declarations. Over-request memory and it can't pack the machine; under-request and the job may fail.
                </span></li>
                <li class="flex items-start"><span class="text-primary mr-3 mt-1">•</span><span>
                    Prioritize <a href="https://slurm.schedmd.com/high_throughput.html" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">throughput</a> (number of jobs executing and moving through the queue) over latency (this interactive user build is going to run quickly). A batch scheduler is happy to make a job wait if that keeps every machine and license busy, which is a good trade for a six-hour run and a bad one for a ten-second one.
                </span></li>
                <li class="flex items-start"><span class="text-primary mr-3 mt-1">•</span><span>
                    Have a low cardinality of job types and <a href="https://www.ibm.com/docs/en/spectrum-lsf/10.1.0?topic=reference-lsbqueues" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">resource queues</a>, making it easier for the scheduler to fill a fixed number of partitions. In LSF, a queue carries a scheduling policy that every job in it shares, so a few well-chosen queues (short, long, GPU) keep things simple for the scheduler, while hundreds of one-off queues and job shapes give it far more to juggle.
                </span></li>
            </ul>
        </div>

        <p>
            Some workloads fit that profile. The core dev loop is the opposite: builds, lints, and smoke tests are short, repetitive, and care about
            latency more than throughput.
        </p>

        <h2 class="text-2xl font-bold text-primary mt-8 mb-4">The Cost of Scheduling Complexity</h2>

        <p>
            Those first two properties are pretty costly :(. Matching many differently shaped jobs against many resource constraints
            (cores, memory, licenses, GPUs) is a multi-dimensional packing problem (formally, <a href="https://arxiv.org/abs/2104.13362" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">vector bin packing</a>), which is NP-hard in the general case. So real schedulers don't
            search for an optimal placement; they run periodic scheduling passes with heuristics and bounded look-ahead (e.g. the <a href="https://xia.cs.cmu.edu/resources/Documents/grandl_sigcomm14.pdf" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">Tetris</a> scheduler). Every queue, resource
            requirement, reservation, and preemption rule adds work to that pass, and every job in the system pays for it whether or not it uses
            the feature.
        </p>
        <br>
        <p>
            That cost shows up as <strong>queue time and scheduling overhead</strong>: the gap between a job being ready to run and actually
            starting. For a four-hour regression, a few seconds of dispatch latency is invisible. For a lint run or a smoke test that takes ten
            seconds, it is the whole job. And the schedulers' own tuning guides describe the tradeoff directly: LSF's docs note that a lower
            <a href="https://www.ibm.com/support/knowledgecenter/SSWRJV_10.1.0/lsf_performance_tuning/chap_tune_cluster.html" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">scheduling interval</a>
            gets jobs scheduled faster but leaves the master daemon less time to respond to users, and Slurm's
            <a href="https://slurm.schedmd.com/sched_config.html" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">scheduling guide</a>
            warns that a longer backfill look-ahead means more overhead and less responsiveness.
        </p>

        <div class="bg-base-200 rounded-lg p-6 my-6">
<svg viewBox="0 0 640 250" class="w-full h-auto text-base-content" role="img" aria-label="One scheduling pass, simplified. Pending jobs wait in several queues with different priorities. The scheduler orders them by queue priority and fair-share, matches cores, memory and licenses to hosts, reserves slots and backfills, and looks for lower-priority jobs to preempt, then dispatches jobs to hosts. The pass repeats every scheduling interval. Labels note that LSF has a scheduling interval setting for how often the pass runs, and Slurm has a backfill look-ahead for how far down the queue it looks.">
<defs><marker id="arr7" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse"><path d="M0 0L10 5L0 10z" fill="currentColor" fill-opacity="0.6"/></marker></defs>
<text x="10" y="16" font-size="11" fill="currentColor" fill-opacity="0.7">pending jobs, by queue</text>
<rect x="10" y="26" width="130" height="30" rx="5" fill="none" stroke="currentColor" stroke-opacity="0.5"/>
<text x="18" y="45" font-size="11" fill="currentColor">priority</text>
<rect x="76" y="34" width="14" height="14" rx="3" fill="#b91c1c"/>
<rect x="95" y="34" width="14" height="14" rx="3" fill="#1d4ed8"/>
<rect x="10" y="62" width="130" height="30" rx="5" fill="none" stroke="currentColor" stroke-opacity="0.5"/>
<text x="18" y="81" font-size="11" fill="currentColor">normal</text>
<rect x="76" y="70" width="14" height="14" rx="3" fill="#0f766e"/>
<rect x="95" y="70" width="14" height="14" rx="3" fill="#d97706"/>
<rect x="114" y="70" width="14" height="14" rx="3" fill="#0f766e"/>
<rect x="10" y="98" width="130" height="30" rx="5" fill="none" stroke="currentColor" stroke-opacity="0.5"/>
<text x="18" y="117" font-size="11" fill="currentColor">night</text>
<rect x="76" y="106" width="14" height="14" rx="3" fill="#1d4ed8"/>
<rect x="95" y="106" width="14" height="14" rx="3" fill="#b91c1c"/>
<rect x="114" y="106" width="14" height="14" rx="3" fill="#d97706"/>
<rect x="10" y="134" width="130" height="30" rx="5" fill="none" stroke="currentColor" stroke-opacity="0.5"/>
<text x="18" y="153" font-size="11" fill="currentColor">idle</text>
<rect x="76" y="142" width="14" height="14" rx="3" fill="#d97706"/>
<rect x="95" y="142" width="14" height="14" rx="3" fill="#0f766e"/>
<line x1="142" y1="98" x2="186" y2="98" stroke="currentColor" stroke-opacity="0.6" marker-end="url(#arr7)"/>
<rect x="190" y="10" width="290" height="172" rx="8" fill="#475569" fill-opacity="0.12" stroke="#475569" stroke-width="2"/>
<text x="335" y="30" font-size="12" font-weight="600" text-anchor="middle" fill="currentColor">one scheduling pass</text>
<rect x="206" y="42" width="258" height="28" rx="5" fill="none" stroke="currentColor" stroke-opacity="0.5"/>
<text x="218" y="60" font-size="11" fill="currentColor">1. order by queue priority, fair-share</text>
<rect x="206" y="76" width="258" height="28" rx="5" fill="none" stroke="currentColor" stroke-opacity="0.5"/>
<text x="218" y="94" font-size="11" fill="currentColor">2. match cores, memory, licenses</text>
<rect x="206" y="110" width="258" height="28" rx="5" fill="none" stroke="currentColor" stroke-opacity="0.5"/>
<text x="218" y="128" font-size="11" fill="currentColor">3. reserve slots and backfill</text>
<rect x="206" y="144" width="258" height="28" rx="5" fill="none" stroke="currentColor" stroke-opacity="0.5"/>
<text x="218" y="162" font-size="11" fill="currentColor">4. find lower-priority jobs to preempt</text>
<line x1="482" y1="96" x2="508" y2="96" stroke="currentColor" stroke-opacity="0.6" marker-end="url(#arr7)"/>
<rect x="510" y="76" width="120" height="40" rx="6" fill="#7c3aed" fill-opacity="0.2" stroke="#7c3aed" stroke-width="2"/>
<text x="570" y="101" font-size="12" font-weight="600" text-anchor="middle" fill="currentColor">dispatch to hosts</text>
<path d="M570 118 L570 204 L335 204 L335 186" fill="none" stroke="currentColor" stroke-opacity="0.6" marker-end="url(#arr7)"/>
<text x="190" y="224" font-size="11" fill="currentColor">scheduling interval (LSF): how often the pass runs</text>
<text x="190" y="240" font-size="11" fill="currentColor">backfill look-ahead (Slurm): how far down the queue it looks</text>
</svg>
            <p class="text-sm text-base-content/60 mt-4 italic text-center">
                One scheduling pass, simplified. Each queue, requirement, reservation, and preemption rule is another thing to check, and the pass repeats on every scheduling interval.
            </p>
        </div>

        <br>
        <p>
            This is the pain developers feel when they try to use a batch scheduler for everyday work. A simple interactive job waits in line before it
            even starts. Or the queue backs up because of poor scheduling, say a few huge jobs sitting ahead of the quick ones, and everything behind
            them stalls. From the developer's perspective, none of that looks like a hard packing decision. It just looks like the tool is slow.
        </p>
        <br>
        <p>
            The <a href="https://people.eecs.berkeley.edu/~matei/papers/2013/sosp_sparrow.pdf" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">Sparrow paper</a> from Berkeley makes this point sharply for very short tasks. With 100ms tasks, it argues, any scheduling delay beyond tens
            of milliseconds is intolerable, and a centralized scheduler can't make the million-plus decisions per second a large cluster needs, so
            Sparrow gives up many sophisticated scheduling features in exchange for throughput and latency. Its tasks are much shorter than what batch
            schedulers deal with, but the tradeoff has the same shape: the richer the scheduling model, the more each job pays in waiting time.
        </p>

        <br>
        <p>
            This isn't unique to batch schedulers. Kubernetes places a pod by filtering out the nodes that can't run it, then ranking the rest and
            picking the best. Ranking every node gets slow in a big cluster, so by default the scheduler
            <a href="https://kubernetes.io/docs/concepts/scheduling-eviction/scheduler-perf-tuning/" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">stops once it has found enough candidates</a>:
            half the nodes in a 100-node cluster, 10% at 5,000. Newer versions also reuse results for pods with equivalent constraints. Both shortcuts trade placement quality for speed, settling for a good-enough answer.
        </p>
        <br>

        <!-- TODO: put a number on "X" if you can: measured time-to-start per stage on your LSF cluster, or time-to-start vs number of queues / distinct
             rusage strings. See batch-research-notes.md. -->

        <h2 class="text-2xl font-bold text-primary mt-8 mb-4">Case Study: Hardware Regressions</h2>

        <p>
            Let's take the case of <a href="https://en.wikipedia.org/wiki/Regression_testing" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">hardware regressions</a>. A regression is a large suite of tests that gets run regularly as the design evolves, to check that changes haven't broken anything that used
            to work (and, with randomly seeded runs, to keep hunting for new bugs). For a chip, each test means taking the design's source code (written in RTL, a hardware description language) plus a test harness,
            building them into an executable that simulates the chip, and then running that simulation on an input, which may be fixed or randomly
            seeded. All of the deterministic parts (compiling and running the non-random tests) can be cached by a modern build system. That leaves
            the randomly seeded runs, which make up most of the compute in a big regression, as the part that really needs a batch scheduler.
        </p>

        <!-- TODO: consider adding numbers for the share of big-regression compute that is seeded runs (see batch-research-notes.md, question 1). -->

        <br>
        <p>
            RTL designers (who write the chip's logic) and design verification (DV) engineers (who write the tests that check it) share the same
            loop: check out the design, make a change, build a simulation model, run smoke tests, and push, over and over, with CI repeating it on
            every push.
        </p>
        <br>
        <p>
            Nearly everything in that loop is a pure function of its inputs (the RTL, the testbench, the tool version, and the flags), which is
            exactly what content-addressed caching is good at. My former colleague Varun Koyyalagunta wrote up how this played out at Tenstorrent in
            <a href="https://dvcon-proceedings.org/wp-content/uploads/1132-Using-a-modern-software-build-system-to-speed-up-complex-hardware-design.pdf" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">Using a modern software build system to speed up complex hardware design</a>:
            smoke runs that took over an hour from scratch dropped to about 3 minutes on a full remote cache hit, and a full hit doesn't check out a
            simulation license at all.
        </p>

        <div class="bg-base-200 rounded-lg p-6 my-6">
<svg viewBox="0 0 640 250" class="w-full h-auto text-base-content" role="img" aria-label="An illustrative action graph for a small Verilog design. Four source files, alu.v, regfile.v, top.v, and tb.sv, are each analyzed by a vlogan action. A vcs action combines the results and produces the simv binary. Three test actions, plus test equals add, load, and branch, each run simv.">
<defs><marker id="arr9" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse"><path d="M0 0L10 5L0 10z" fill="currentColor" fill-opacity="0.6"/></marker></defs>
<rect x="10" y="18" width="84" height="26" rx="6" fill="none" stroke="currentColor" stroke-opacity="0.55"/>
<text x="52.0" y="35.0" font-size="11" text-anchor="middle" fill="currentColor">alu.v</text>
<line x1="94" y1="31" x2="118" y2="31" stroke="currentColor" stroke-opacity="0.6" marker-end="url(#arr9)"/>
<rect x="120" y="18" width="76" height="26" rx="6" fill="#7c3aed" fill-opacity="0.2" stroke="#7c3aed" stroke-width="2"/>
<text x="158.0" y="35.0" font-size="11" text-anchor="middle" font-weight="600" fill="currentColor">vlogan</text>
<line x1="196" y1="31" x2="246" y2="83.0" stroke="currentColor" stroke-opacity="0.6" marker-end="url(#arr9)"/>
<rect x="10" y="58" width="84" height="26" rx="6" fill="none" stroke="currentColor" stroke-opacity="0.55"/>
<text x="52.0" y="75.0" font-size="11" text-anchor="middle" fill="currentColor">regfile.v</text>
<line x1="94" y1="71" x2="118" y2="71" stroke="currentColor" stroke-opacity="0.6" marker-end="url(#arr9)"/>
<rect x="120" y="58" width="76" height="26" rx="6" fill="#7c3aed" fill-opacity="0.2" stroke="#7c3aed" stroke-width="2"/>
<text x="158.0" y="75.0" font-size="11" text-anchor="middle" font-weight="600" fill="currentColor">vlogan</text>
<line x1="196" y1="71" x2="246" y2="89.0" stroke="currentColor" stroke-opacity="0.6" marker-end="url(#arr9)"/>
<rect x="10" y="98" width="84" height="26" rx="6" fill="none" stroke="currentColor" stroke-opacity="0.55"/>
<text x="52.0" y="115.0" font-size="11" text-anchor="middle" fill="currentColor">top.v</text>
<line x1="94" y1="111" x2="118" y2="111" stroke="currentColor" stroke-opacity="0.6" marker-end="url(#arr9)"/>
<rect x="120" y="98" width="76" height="26" rx="6" fill="#7c3aed" fill-opacity="0.2" stroke="#7c3aed" stroke-width="2"/>
<text x="158.0" y="115.0" font-size="11" text-anchor="middle" font-weight="600" fill="currentColor">vlogan</text>
<line x1="196" y1="111" x2="246" y2="95.0" stroke="currentColor" stroke-opacity="0.6" marker-end="url(#arr9)"/>
<rect x="10" y="138" width="84" height="26" rx="6" fill="none" stroke="currentColor" stroke-opacity="0.55"/>
<text x="52.0" y="155.0" font-size="11" text-anchor="middle" fill="currentColor">tb.sv</text>
<line x1="94" y1="151" x2="118" y2="151" stroke="currentColor" stroke-opacity="0.6" marker-end="url(#arr9)"/>
<rect x="120" y="138" width="76" height="26" rx="6" fill="#7c3aed" fill-opacity="0.2" stroke="#7c3aed" stroke-width="2"/>
<text x="158.0" y="155.0" font-size="11" text-anchor="middle" font-weight="600" fill="currentColor">vlogan</text>
<line x1="196" y1="151" x2="246" y2="101.0" stroke="currentColor" stroke-opacity="0.6" marker-end="url(#arr9)"/>
<rect x="248" y="70" width="96" height="44" rx="6" fill="#7c3aed" fill-opacity="0.2" stroke="#7c3aed" stroke-width="2"/>
<text x="296.0" y="96.0" font-size="11" text-anchor="middle" font-weight="600" fill="currentColor">vcs</text>
<line x1="344" y1="92" x2="378" y2="92" stroke="currentColor" stroke-opacity="0.6" marker-end="url(#arr9)"/>
<rect x="380" y="78" width="90" height="28" rx="6" fill="none" stroke="currentColor" stroke-opacity="0.55"/>
<text x="425.0" y="96.0" font-size="11" text-anchor="middle" fill="currentColor">simv</text>
<line x1="470" y1="92" x2="518" y2="48" stroke="currentColor" stroke-opacity="0.6" marker-end="url(#arr9)"/>
<rect x="520" y="34" width="110" height="28" rx="6" fill="#7c3aed" fill-opacity="0.2" stroke="#7c3aed" stroke-width="2"/>
<text x="575.0" y="52.0" font-size="11" text-anchor="middle" font-weight="600" fill="currentColor">+test=add</text>
<line x1="470" y1="92" x2="518" y2="92" stroke="currentColor" stroke-opacity="0.6" marker-end="url(#arr9)"/>
<rect x="520" y="78" width="110" height="28" rx="6" fill="#7c3aed" fill-opacity="0.2" stroke="#7c3aed" stroke-width="2"/>
<text x="575.0" y="96.0" font-size="11" text-anchor="middle" font-weight="600" fill="currentColor">+test=load</text>
<line x1="470" y1="92" x2="518" y2="136" stroke="currentColor" stroke-opacity="0.6" marker-end="url(#arr9)"/>
<rect x="520" y="122" width="110" height="28" rx="6" fill="#7c3aed" fill-opacity="0.2" stroke="#7c3aed" stroke-width="2"/>
<text x="575.0" y="140.0" font-size="11" text-anchor="middle" font-weight="600" fill="currentColor">+test=branch</text>
<rect x="10" y="222" width="14" height="14" rx="3" fill="#7c3aed" fill-opacity="0.2" stroke="#7c3aed" stroke-width="2"/>
<text x="30" y="233" font-size="11" fill="currentColor">action</text>
<rect x="100" y="222" width="14" height="14" rx="3" fill="none" stroke="currentColor" stroke-opacity="0.55"/>
<text x="120" y="233" font-size="11" fill="currentColor">file</text>
</svg>
<svg viewBox="0 0 640 56" class="w-full h-auto text-base-content" role="img" aria-label="An arrow from the action graph down to the BuildBarn architecture diagram: the actions are handed to a remote execution backend.">
<defs><marker id="arr10" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse"><path d="M0 0L10 5L0 10z" fill="currentColor" fill-opacity="0.6"/></marker></defs>
<line x1="320" y1="6" x2="320" y2="46" stroke="currentColor" stroke-opacity="0.6" stroke-width="2" marker-end="url(#arr10)"/>
</svg>
            <div class="flex justify-center">
                <img src="/static/images/buildbarn_architecture.png" alt="BuildBarn architecture diagram showing a Bazel client connecting through RPC demultiplexing to a content-addressable storage and action cache, a scheduler, and worker nodes" class="rounded-lg max-w-full h-auto" />
            </div>
            <p class="text-sm text-base-content/60 mt-4 italic text-center">
                Top: an illustrative action graph for a small Verilog design. Each file is analyzed, VCS builds the simv binary, and tests run it. Each action is a pure function of its inputs. Bottom: BuildBarn, one open source backend that runs those actions on workers and caches the results. I describe how it works in
                <a href="/blog/so-what-is-a-build-system-for-anyway" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">So, What is a Build System Anyway?</a>
            </p>
        </div>



        <br>
        <p>
            If we view the hardware regression as a pipeline of mostly cacheable steps, we can break it up into smaller pieces, only some of which
            really need to run in a high-throughput, complex-resource environment.
        </p>

        <div class="bg-base-200 rounded-lg p-6 my-6">
<svg viewBox="0 0 640 232" class="w-full h-auto text-base-content" role="img" aria-label="A regression broken into pieces. Source RTL and tests feed two parallel branches, unit A and unit B, each with compile, sim model, and smoke test steps. Unit A changed, so its branch re-runs on a persistent worker. Unit B is a cache hit and is skipped. Both branches feed a large set of seeded runs, which belong on a batch scheduler. A bracket labels the first three columns as the dev loop and CI, and the last as the big regressions.">
<defs><marker id="arr3" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse"><path d="M0 0L10 5L0 10z" fill="currentColor" fill-opacity="0.6"/></marker></defs>
<text x="62.0" y="18" font-size="11" text-anchor="middle" fill="currentColor" fill-opacity="0.7">source</text>
<text x="190.0" y="18" font-size="11" text-anchor="middle" fill="currentColor" fill-opacity="0.7">compile</text>
<text x="318.0" y="18" font-size="11" text-anchor="middle" fill="currentColor" fill-opacity="0.7">sim model</text>
<text x="446.0" y="18" font-size="11" text-anchor="middle" fill="currentColor" fill-opacity="0.7">smoke tests</text>
<text x="574.0" y="18" font-size="11" text-anchor="middle" fill="currentColor" fill-opacity="0.7">regression</text>
<rect x="10" y="60" width="104" height="50" rx="6" fill="none" stroke="currentColor" stroke-opacity="0.6"/>
<text x="62.0" y="82.0" font-size="11" font-weight="600" text-anchor="middle" fill="currentColor" fill-opacity="1">RTL + tests</text>
<text x="62.0" y="97.0" font-size="11" text-anchor="middle" fill="currentColor" fill-opacity="1">(unit A changed)</text>
<rect x="138" y="30" width="104" height="40" rx="6" fill="#7c3aed" fill-opacity="0.2" stroke="#7c3aed" stroke-width="2"/>
<text x="190.0" y="47.0" font-size="11" font-weight="600" text-anchor="middle" fill="currentColor" fill-opacity="1">Compile</text>
<text x="190.0" y="62.0" font-size="11" text-anchor="middle" fill="currentColor" fill-opacity="1">unit A</text>
<rect x="266" y="30" width="104" height="40" rx="6" fill="#7c3aed" fill-opacity="0.2" stroke="#7c3aed" stroke-width="2"/>
<text x="318.0" y="47.0" font-size="11" font-weight="600" text-anchor="middle" fill="currentColor" fill-opacity="1">Sim model</text>
<text x="318.0" y="62.0" font-size="11" text-anchor="middle" fill="currentColor" fill-opacity="1">unit A</text>
<rect x="394" y="30" width="104" height="40" rx="6" fill="#7c3aed" fill-opacity="0.2" stroke="#7c3aed" stroke-width="2"/>
<text x="446.0" y="47.0" font-size="11" font-weight="600" text-anchor="middle" fill="currentColor" fill-opacity="1">Smoke tests</text>
<text x="446.0" y="62.0" font-size="11" text-anchor="middle" fill="currentColor" fill-opacity="1">unit A</text>
<rect x="138" y="100" width="104" height="40" rx="6" fill="none" stroke="currentColor" stroke-opacity="0.45" stroke-dasharray="4 3"/>
<text x="190.0" y="117.0" font-size="11" font-weight="600" text-anchor="middle" fill="currentColor" fill-opacity="0.55">Compile</text>
<text x="190.0" y="132.0" font-size="11" text-anchor="middle" fill="currentColor" fill-opacity="0.55">unit B</text>
<rect x="266" y="100" width="104" height="40" rx="6" fill="none" stroke="currentColor" stroke-opacity="0.45" stroke-dasharray="4 3"/>
<text x="318.0" y="117.0" font-size="11" font-weight="600" text-anchor="middle" fill="currentColor" fill-opacity="0.55">Sim model</text>
<text x="318.0" y="132.0" font-size="11" text-anchor="middle" fill="currentColor" fill-opacity="0.55">unit B</text>
<rect x="394" y="100" width="104" height="40" rx="6" fill="none" stroke="currentColor" stroke-opacity="0.45" stroke-dasharray="4 3"/>
<text x="446.0" y="117.0" font-size="11" font-weight="600" text-anchor="middle" fill="currentColor" fill-opacity="0.55">Smoke tests</text>
<text x="446.0" y="132.0" font-size="11" text-anchor="middle" fill="currentColor" fill-opacity="0.55">unit B</text>
<rect x="522" y="60" width="104" height="50" rx="6" fill="#475569" fill-opacity="0.25" stroke="#475569" stroke-width="2"/>
<text x="574.0" y="82.0" font-size="11" font-weight="600" text-anchor="middle" fill="currentColor" fill-opacity="1">Seeded runs</text>
<text x="574.0" y="97.0" font-size="11" text-anchor="middle" fill="currentColor" fill-opacity="1">x 1000s</text>
<line x1="114" y1="80" x2="136" y2="50.0" stroke="currentColor" stroke-opacity="0.6" marker-end="url(#arr3)"/>
<line x1="114" y1="90" x2="136" y2="120.0" stroke="currentColor" stroke-opacity="0.35" stroke-dasharray="4 3" marker-end="url(#arr3)"/>
<line x1="242" y1="50.0" x2="264" y2="50.0" stroke="currentColor" stroke-opacity="0.6" marker-end="url(#arr3)"/>
<line x1="370" y1="50.0" x2="392" y2="50.0" stroke="currentColor" stroke-opacity="0.6" marker-end="url(#arr3)"/>
<line x1="242" y1="120.0" x2="264" y2="120.0" stroke="currentColor" stroke-opacity="0.35" stroke-dasharray="4 3" marker-end="url(#arr3)"/>
<line x1="370" y1="120.0" x2="392" y2="120.0" stroke="currentColor" stroke-opacity="0.35" stroke-dasharray="4 3" marker-end="url(#arr3)"/>
<line x1="498" y1="50.0" x2="520" y2="78" stroke="currentColor" stroke-opacity="0.6" marker-end="url(#arr3)"/>
<line x1="498" y1="120.0" x2="520" y2="92" stroke="currentColor" stroke-opacity="0.35" stroke-dasharray="4 3" marker-end="url(#arr3)"/>
<path d="M138 152 L138 158 L498 158 L498 152" fill="none" stroke="#7c3aed" stroke-width="2"/>
<text x="318.0" y="176" font-size="12" text-anchor="middle" fill="currentColor">Dev loop and CI: cache hits + persistent workers</text>
<path d="M522 152 L522 158 L626 158 L626 152" fill="none" stroke="#475569" stroke-width="2"/>
<text x="574.0" y="176" font-size="12" text-anchor="middle" fill="currentColor">Regressions: batch</text>
<rect x="10" y="198" width="14" height="14" rx="3" fill="#7c3aed" fill-opacity="0.2" stroke="#7c3aed" stroke-width="2"/>
<text x="30" y="209" font-size="11" fill="currentColor">re-run (cache miss)</text>
<rect x="180" y="198" width="14" height="14" rx="3" fill="none" stroke="currentColor" stroke-opacity="0.45" stroke-dasharray="4 3"/>
<text x="200" y="209" font-size="11" fill="currentColor">cache hit, skipped</text>
<rect x="350" y="198" width="14" height="14" rx="3" fill="#475569" fill-opacity="0.25" stroke="#475569" stroke-width="2"/>
<text x="370" y="209" font-size="11" fill="currentColor">needs the batch scheduler</text>
</svg>
            <p class="text-sm text-base-content/60 mt-4 italic text-center">
                A regression broken into pieces. If only unit A changed, only its branch re-runs, on persistent workers, while unit B's work is a cache hit. The large seeded runs are the part that still belongs on a batch scheduler.
            </p>
        </div>

        <p>
            This only pays off if the flow decomposes this finely. With one monolithic compile, any RTL edit invalidates everything and the cache buys
            you nothing, which is why things like <a href="https://dvcon-proceedings.org/wp-content/uploads/an-approach-for-faster-compilation-of-complex-verification-environment-the-usb3-0-experience.pdf" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">partition compile</a> and <a href="https://blogs.sw.siemens.com/verificationhorizons/2021/05/17/expediting-simulation-turn-around-time-with-incremental-build-flows/" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">per-block elaboration</a> matter.
        </p>

        <br>
        <p>
            Coincidentally enough, build systems also do extremely well when you have a low cardinality of scheduling complexity (the extreme case being that all workloads are
            the same size, or at the very least, can be chunked into groups like small, medium, and large). You have <a href="https://github.com/buildbarn/bb-remote-execution" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">persistent workers</a> that are able to
            instantly take your DAG of well-specified task dependencies, distribute it across a fleet of workers, and aggressively cache the results at
            every granularity of the DAG for subsequent builds.
        </p>
        <br>
        <p>
            Breaking the regression into pieces with different performance requirements gets you both: high throughput for the slow, expensive jobs,
            and fast turnaround for the interactive ones in the developer's (or possibly agent's) iterative development loop.
        </p>

        <div class="bg-base-200 rounded-lg p-6 my-6">
<svg viewBox="0 0 640 238" class="w-full h-auto text-base-content" role="img" aria-label="Two panels. On the left, before: a cluster where every node runs a differently shaped job, shown as many different colors. On the right, after: short cacheable actions run on a uniform pool of persistent workers, and the batch fleet runs mostly one shape, seeded regression runs, with a few licensed and GPU jobs.">
<line x1="320" y1="10" x2="320" y2="196" stroke="currentColor" stroke-opacity="0.15"/>
<text x="10" y="20" font-size="13" font-weight="600" fill="currentColor">Before: everything goes through batch</text>
<rect x="10" y="34" width="28" height="28" rx="5" fill="#0f766e"/>
<rect x="44" y="34" width="28" height="28" rx="5" fill="#9ca3af" fill-opacity="0.35"/>
<rect x="78" y="34" width="28" height="28" rx="5" fill="#d97706"/>
<rect x="112" y="34" width="28" height="28" rx="5" fill="#9ca3af" fill-opacity="0.35"/>
<rect x="146" y="34" width="28" height="28" rx="5" fill="#9ca3af" fill-opacity="0.35"/>
<rect x="180" y="34" width="28" height="28" rx="5" fill="#9ca3af" fill-opacity="0.35"/>
<rect x="214" y="34" width="28" height="28" rx="5" fill="#0f766e"/>
<rect x="248" y="34" width="28" height="28" rx="5" fill="#0f766e"/>
<rect x="10" y="68" width="28" height="28" rx="5" fill="#0f766e"/>
<rect x="44" y="68" width="28" height="28" rx="5" fill="#9ca3af" fill-opacity="0.35"/>
<rect x="78" y="68" width="28" height="28" rx="5" fill="#d97706"/>
<rect x="112" y="68" width="28" height="28" rx="5" fill="#1d4ed8"/>
<rect x="146" y="68" width="28" height="28" rx="5" fill="#1d4ed8"/>
<rect x="180" y="68" width="28" height="28" rx="5" fill="#9ca3af" fill-opacity="0.35"/>
<rect x="214" y="68" width="28" height="28" rx="5" fill="#0f766e"/>
<rect x="248" y="68" width="28" height="28" rx="5" fill="#0f766e"/>
<rect x="10" y="102" width="28" height="28" rx="5" fill="#d97706"/>
<rect x="44" y="102" width="28" height="28" rx="5" fill="#d97706"/>
<rect x="78" y="102" width="28" height="28" rx="5" fill="#9ca3af" fill-opacity="0.35"/>
<rect x="112" y="102" width="28" height="28" rx="5" fill="#1d4ed8"/>
<rect x="146" y="102" width="28" height="28" rx="5" fill="#b91c1c"/>
<rect x="180" y="102" width="28" height="28" rx="5" fill="#0f766e"/>
<rect x="214" y="102" width="28" height="28" rx="5" fill="#1d4ed8"/>
<rect x="248" y="102" width="28" height="28" rx="5" fill="#b91c1c"/>
<rect x="10" y="136" width="28" height="28" rx="5" fill="#b91c1c"/>
<rect x="44" y="136" width="28" height="28" rx="5" fill="#d97706"/>
<rect x="78" y="136" width="28" height="28" rx="5" fill="#9ca3af" fill-opacity="0.35"/>
<rect x="112" y="136" width="28" height="28" rx="5" fill="#9ca3af" fill-opacity="0.35"/>
<rect x="146" y="136" width="28" height="28" rx="5" fill="#d97706"/>
<rect x="180" y="136" width="28" height="28" rx="5" fill="#d97706"/>
<rect x="214" y="136" width="28" height="28" rx="5" fill="#b91c1c"/>
<rect x="248" y="136" width="28" height="28" rx="5" fill="#d97706"/>
<text x="303" y="102" font-size="20" text-anchor="middle" fill="currentColor" fill-opacity="0.6">→</text>
<text x="340" y="20" font-size="13" font-weight="600" fill="currentColor">After: split by shape</text>
<text x="340" y="38" font-size="11" fill="currentColor" fill-opacity="0.7">persistent workers (build system)</text>
<rect x="340" y="44" width="28" height="28" rx="5" fill="#7c3aed"/>
<rect x="374" y="44" width="28" height="28" rx="5" fill="#7c3aed"/>
<rect x="408" y="44" width="28" height="28" rx="5" fill="#7c3aed"/>
<rect x="442" y="44" width="28" height="28" rx="5" fill="#7c3aed"/>
<rect x="476" y="44" width="28" height="28" rx="5" fill="#7c3aed"/>
<rect x="510" y="44" width="28" height="28" rx="5" fill="#7c3aed"/>
<rect x="544" y="44" width="28" height="28" rx="5" fill="#7c3aed"/>
<rect x="578" y="44" width="28" height="28" rx="5" fill="#7c3aed"/>
<rect x="340" y="78" width="28" height="28" rx="5" fill="#7c3aed"/>
<rect x="374" y="78" width="28" height="28" rx="5" fill="#7c3aed"/>
<rect x="408" y="78" width="28" height="28" rx="5" fill="#7c3aed"/>
<rect x="442" y="78" width="28" height="28" rx="5" fill="#7c3aed"/>
<rect x="476" y="78" width="28" height="28" rx="5" fill="#7c3aed"/>
<rect x="510" y="78" width="28" height="28" rx="5" fill="#7c3aed"/>
<rect x="544" y="78" width="28" height="28" rx="5" fill="#7c3aed"/>
<rect x="578" y="78" width="28" height="28" rx="5" fill="#7c3aed"/>
<text x="340" y="126" font-size="11" fill="currentColor" fill-opacity="0.7">batch fleet</text>
<rect x="340" y="132" width="28" height="28" rx="5" fill="#475569"/>
<rect x="374" y="132" width="28" height="28" rx="5" fill="#475569"/>
<rect x="408" y="132" width="28" height="28" rx="5" fill="#475569"/>
<rect x="442" y="132" width="28" height="28" rx="5" fill="#475569"/>
<rect x="476" y="132" width="28" height="28" rx="5" fill="#475569"/>
<rect x="510" y="132" width="28" height="28" rx="5" fill="#475569"/>
<rect x="544" y="132" width="28" height="28" rx="5" fill="#b91c1c"/>
<rect x="578" y="132" width="28" height="28" rx="5" fill="#475569"/>
<rect x="340" y="166" width="28" height="28" rx="5" fill="#475569"/>
<rect x="374" y="166" width="28" height="28" rx="5" fill="#475569"/>
<rect x="408" y="166" width="28" height="28" rx="5" fill="#1d4ed8"/>
<rect x="442" y="166" width="28" height="28" rx="5" fill="#475569"/>
<rect x="476" y="166" width="28" height="28" rx="5" fill="#475569"/>
<rect x="510" y="166" width="28" height="28" rx="5" fill="#475569"/>
<rect x="544" y="166" width="28" height="28" rx="5" fill="#475569"/>
<rect x="578" y="166" width="28" height="28" rx="5" fill="#9ca3af" fill-opacity="0.35"/>
<rect x="10" y="215" width="14" height="14" rx="3" fill="#7c3aed"/>
<text x="30" y="226" font-size="11" fill="currentColor">short, cacheable actions</text>
<rect x="190" y="215" width="14" height="14" rx="3" fill="#475569"/>
<text x="210" y="226" font-size="11" fill="currentColor">seeded regression runs</text>
<rect x="370" y="215" width="14" height="14" rx="3" fill="#b91c1c"/>
<text x="390" y="226" font-size="11" fill="currentColor">licensed + high memory</text>
<rect x="535" y="215" width="14" height="14" rx="3" fill="#1d4ed8"/>
<text x="555" y="226" font-size="11" fill="currentColor">GPU</text>
</svg>
            <p class="text-sm text-base-content/60 mt-4 italic text-center">
                An illustration of the effect. Before, every job is a different shape and the scheduler is repacking a high-cardinality fleet. After, short cacheable actions move to uniform persistent workers, and the batch fleet is left with mostly one shape plus a few special cases.
            </p>
        </div>
        <br>
        <p>
            That is the part that matters for the scheduler. Once the short, cacheable work is gone, the batch fleet sees a few repeated shapes instead of
            a different one for every job, which is the low-cardinality case batch schedulers are good at.
        </p>


        <h2 class="text-2xl font-bold text-primary mt-8 mb-4">Doing This Idiomatically in LSF</h2>

        <p>
            Now, it is true that LSF and Slurm have features for expressing this kind of structure.
        </p>
        <br>
        <p>
            Here is an example of how you could translate your EDA regression into an "idiomatic" representation in LSF (job arrays, job groups,
            and job dependencies).
        </p>

        <div class="bg-base-200 rounded-lg p-6 my-6">
            <div class="overflow-x-auto">
                <p class="text-xs text-base-content/50 mb-2 font-mono">regress.sh (LSF)</p>
                <pre class="text-sm font-mono"><code># 0. Create the group first (limits can't be set on auto-created groups)
bgadd -L 500 /regress/$COMMIT

# 1. Build the simulatable executable
bsub -J build_simv -g /regress/$COMMIT -q build -n 8 \\
     -R "rusage[mem=64000, vcs_lic=1]" \\
     ./build_simv.sh $COMMIT

# 2. Fan out seeded tests (default array max is 1000; raise MAX_JOB_ARRAY_SIZE for more)
bsub -J "sim[1-1000]%200" -g /regress/$COMMIT -q regress \\
     -w "done(build_simv)" \\
     -R "rusage[mem=16000, vcs_lic=1]" \\
     ./run_test.sh \\$LSB_JOBINDEX

# 3. Merge coverage once all elements have finished, pass or fail
bsub -J merge_cov -g /regress/$COMMIT -q merge \\
     -w "ended(sim)" \\
     ./merge_coverage.sh $COMMIT</code></pre>
            </div>
            <p class="text-sm text-base-content/60 mt-4 italic">
                A regression expressed idiomatically in LSF: a job group to cap concurrency, an array of seeded runs, and job dependencies between stages. Queue names and the <code>vcs_lic</code> resource are illustrative.
            </p>
        </div>

        <p>
            This works, and for the big regressions it is the right shape: a big array of seeded runs, all the same shape, is
            exactly what job arrays are for. I wouldn't argue with that.
        </p>
        <br>
        <p>
            But at a certain point, you are essentially building a DAG overlay on top of batch-scheduled jobs, with the consequence that all of your
            scheduling SLAs are satisfied by someone else's scheduling algorithm. And now you have to deal with the full complexity of batch jobs, random issues included: a host goes down, a license isn't free, a job gets preempted. And nothing knows that <code>build_simv</code> already ran on the same RTL, so skipping the rebuild means writing a hash check and a
            cache directory into the wrapper script, which is a small build system written in bash.
        </p>
        <br>
        <p>
            It is fair to ask whether this is just a tuning problem. LSF has interactive queues, <code>bsub -I</code>, preemption, and slot reservation,
            all aimed at the latency-sensitive case, and they do help. But they still run through the same scheduler, so they are part of the tradeoff
            above, not an escape from it. <a href="https://www.ibm.com/support/knowledgecenter/SSWRJV_10.1.0/lsf_admin/job_arrays_lsf.html" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">Arrays</a> and <a href="https://www.ibm.com/support/knowledgecenter/SSWRJV_10.1.0/lsf_command_ref/bgadd.1.html" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">job groups</a> reduce per-job overhead and let you cap load, which is a real improvement, but they only make it cheaper to run
            many similar jobs. They can't tell you which of those jobs you didn't need to run (build/test caching).
        </p>

        <h2 class="text-2xl font-bold text-primary mt-8 mb-4">A Hybrid Approach</h2>

        <p>
            The trick is to keep work out of the batch scheduler that doesn't need to be there. The seeded regression runs stay. The short, cacheable,
            latency-sensitive rest goes to the build system, whose persistent workers
            are just the queue-and-identical-workers design from the start of this post.
        </p>
        <br>
        <p>
            There are a few ways to wire the two together:
        </p>

        <div class="bg-base-200 rounded-lg p-5 my-6">
            <ul class="space-y-3">
                <li class="flex items-start"><span class="text-primary mr-3 mt-1">•</span><span>
                    <strong>Translate each action into a scheduler request</strong>. Simple, but every action pays dispatch cost.
                </span></li>
                <li class="flex items-start"><span class="text-primary mr-3 mt-1">•</span><span>
                    <strong>Run the workers as batch jobs</strong>, known as <a href="https://arxiv.org/abs/1508.04180" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">"pilot jobs"</a>. The scheduler hands machines and licenses to warm workers once, and the build system feeds them actions directly.
                </span></li>
                <li class="flex items-start"><span class="text-primary mr-3 mt-1">•</span><span>
                    <strong>Run the build system on its own fleet</strong>, with the batch scheduler only for the big regressions. No dispatch latency, but a separate pool of machines.
                </span></li>
            </ul>
        </div>

        <p>
            As always, there is no free lunch. A big example of a challenge that arises is license management: in LSF, the <a href="https://www.ibm.com/docs/en/SSWRJV_10.1.0/lsf_command_ref/lim.8.html" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">LIM</a> and its external-resource scripts (<a href="https://www.ibm.com/support/knowledgecenter/SSWRJV_10.1.0/best_practices/floating_software_licenses.html" target="_blank" class="text-primary hover:text-primary-focus underline decoration-2 underline-offset-2 transition-colors">ELIM</a>) are how the scheduler knows which seats are free, including ones it didn't dispatch. Remote build execution needs another mechanism (e.g. plugging into the ELIM). I'm curious how each plays out for hardware flows.
        </p>

        <h2 class="text-2xl font-bold text-primary mt-8 mb-4">Why This Is a Strange Default</h2>

        <p>
            This is why I sort of see "batch schedulers are the default for hardware and scientific computing" as a bit of a strange paradigm.
        </p>
        <br>
        <p>
            I think they are a beneficial abstraction for the big jobs. But most developers making changes, doing builds, and running tests are
            spending the majority of their time trying to actively iterate.
        </p>
        <br>
        <p>
            Low latency really is important, and if batch computing is your default for all jobs, you will have to push the batch scheduling
            platform to its limit of how it can partition machine quota. It is no longer 1992, so we can afford to stop trying to squeeze the mainframe for slots!
        </p>

    </article>
</div>
"""
