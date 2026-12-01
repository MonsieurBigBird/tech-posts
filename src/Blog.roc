module [
    blogPageHtml!,
]

import Shared

blogPageHtml! : {} => Str
blogPageHtml! = |_| Shared.baseLayoutHtml!("Blog - Matt Boisvert", "blog", blogContentHtml)
blogContentHtml =
"""
<div class="hero bg-base-200 rounded-lg p-8 mb-8 relative overflow-hidden">
    <!-- Animated Infrastructure Background -->
    <div class="infrastructure-bg">
        <!-- Floating servers with labels -->
        <div class="floating-server-container">
            <svg class="floating-server w-12 h-12" fill="currentColor" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5" d="M5.25 14.25H18.75M5.25 14.25C3.59315 14.25 2.25 12.9069 2.25 11.25M5.25 14.25C3.59315 14.25 2.25 15.5931 2.25 17.25C2.25 18.9069 3.59315 20.25 5.25 20.25H18.75C20.4069 20.25 21.75 18.9069 21.75 17.25C21.75 15.5931 20.4069 14.25 18.75 14.25M2.25 11.25C2.25 9.59315 3.59315 8.25 5.25 8.25H18.75C20.4069 8.25 21.75 9.59315 21.75 11.25M2.25 11.25C2.25 10.2763 2.5658 9.32893 3.15 8.55L5.7375 5.1C6.37488 4.25016 7.37519 3.75 8.4375 3.75H15.5625C16.6248 3.75 17.6251 4.25016 18.2625 5.1L20.85 8.55C21.4342 9.32893 21.75 10.2763 21.75 11.25M21.75 11.25C21.75 12.9069 20.4069 14.25 18.75 14.25M18.75 17.25H18.7575V17.2575H18.75V17.25ZM18.75 11.25H18.7575V11.2575H18.75V11.25ZM15.75 17.25H15.7575V17.2575H15.75V17.25ZM15.75 11.25H15.7575V11.2575H15.75V11.25Z"/>
            </svg>
            <div class="server-label">web-01</div>
        </div>
        <div class="floating-server-container">
            <svg class="floating-server w-8 h-8" fill="currentColor" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5" d="M5.25 14.25H18.75M5.25 14.25C3.59315 14.25 2.25 12.9069 2.25 11.25M5.25 14.25C3.59315 14.25 2.25 15.5931 2.25 17.25C2.25 18.9069 3.59315 20.25 5.25 20.25H18.75C20.4069 20.25 21.75 18.9069 21.75 17.25C21.75 15.5931 20.4069 14.25 18.75 14.25M2.25 11.25C2.25 9.59315 3.59315 8.25 5.25 8.25H18.75C20.4069 8.25 21.75 9.59315 21.75 11.25M2.25 11.25C2.25 10.2763 2.5658 9.32893 3.15 8.55L5.7375 5.1C6.37488 4.25016 7.37519 3.75 8.4375 3.75H15.5625C16.6248 3.75 17.6251 4.25016 18.2625 5.1L20.85 8.55C21.4342 9.32893 21.75 10.2763 21.75 11.25M21.75 11.25C21.75 12.9069 20.4069 14.25 18.75 14.25M18.75 17.25H18.7575V17.2575H18.75V17.25ZM18.75 11.25H18.7575V11.2575H18.75V11.25ZM15.75 17.25H15.7575V17.2575H15.75V17.25ZM15.75 11.25H15.7575V11.2575H15.75V11.25Z"/>
            </svg>
            <div class="server-label">api-01</div>
        </div>
        <div class="floating-server-container">
            <svg class="floating-server w-10 h-10" fill="currentColor" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5" d="M5.25 14.25H18.75M5.25 14.25C3.59315 14.25 2.25 12.9069 2.25 11.25M5.25 14.25C3.59315 14.25 2.25 15.5931 2.25 17.25C2.25 18.9069 3.59315 20.25 5.25 20.25H18.75C20.4069 20.25 21.75 18.9069 21.75 17.25C21.75 15.5931 20.4069 14.25 18.75 14.25M2.25 11.25C2.25 9.59315 3.59315 8.25 5.25 8.25H18.75C20.4069 8.25 21.75 9.59315 21.75 11.25M2.25 11.25C2.25 10.2763 2.5658 9.32893 3.15 8.55L5.7375 5.1C6.37488 4.25016 7.37519 3.75 8.4375 3.75H15.5625C16.6248 3.75 17.6251 4.25016 18.2625 5.1L20.85 8.55C21.4342 9.32893 21.75 10.2763 21.75 11.25M21.75 11.25C21.75 12.9069 20.4069 14.25 18.75 14.25M18.75 17.25H18.7575V17.2575H18.75V17.25ZM18.75 11.25H18.7575V11.2575H18.75V11.25ZM15.75 17.25H15.7575V17.2575H15.75V17.25ZM15.75 11.25H15.7575V11.2575H15.75V11.25Z"/>
            </svg>
            <div class="server-label">db-01</div>
        </div>
        <div class="floating-server-container">
            <svg class="floating-server w-6 h-6" fill="currentColor" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5" d="M5.25 14.25H18.75M5.25 14.25C3.59315 14.25 2.25 12.9069 2.25 11.25M5.25 14.25C3.59315 14.25 2.25 15.5931 2.25 17.25C2.25 18.9069 3.59315 20.25 5.25 20.25H18.75C20.4069 20.25 21.75 18.9069 21.75 17.25C21.75 15.5931 20.4069 14.25 18.75 14.25M2.25 11.25C2.25 9.59315 3.59315 8.25 5.25 8.25H18.75C20.4069 8.25 21.75 9.59315 21.75 11.25M2.25 11.25C2.25 10.2763 2.5658 9.32893 3.15 8.55L5.7375 5.1C6.37488 4.25016 7.37519 3.75 8.4375 3.75H15.5625C16.6248 3.75 17.6251 4.25016 18.2625 5.1L20.85 8.55C21.4342 9.32893 21.75 10.2763 21.75 11.25M21.75 11.25C21.75 12.9069 20.4069 14.25 18.75 14.25M18.75 17.25H18.7575V17.2575H18.75V17.25ZM18.75 11.25H18.7575V11.2575H18.75V11.25ZM15.75 17.25H15.7575V17.2575H15.75V17.25ZM15.75 11.25H15.7575V11.2575H15.75V11.25Z"/>
            </svg>
            <div class="server-label">cache-01</div>
        </div>
        <div class="floating-server-container">
            <svg class="floating-server w-14 h-14" fill="currentColor" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5" d="M5.25 14.25H18.75M5.25 14.25C3.59315 14.25 2.25 12.9069 2.25 11.25M5.25 14.25C3.59315 14.25 2.25 15.5931 2.25 17.25C2.25 18.9069 3.59315 20.25 5.25 20.25H18.75C20.4069 20.25 21.75 18.9069 21.75 17.25C21.75 15.5931 20.4069 14.25 18.75 14.25M2.25 11.25C2.25 9.59315 3.59315 8.25 5.25 8.25H18.75C20.4069 8.25 21.75 9.59315 21.75 11.25M2.25 11.25C2.25 10.2763 2.5658 9.32893 3.15 8.55L5.7375 5.1C6.37488 4.25016 7.37519 3.75 8.4375 3.75H15.5625C16.6248 3.75 17.6251 4.25016 18.2625 5.1L20.85 8.55C21.4342 9.32893 21.75 10.2763 21.75 11.25M21.75 11.25C21.75 12.9069 20.4069 14.25 18.75 14.25M18.75 17.25H18.7575V17.2575H18.75V17.25ZM18.75 11.25H18.7575V11.2575H18.75V11.25ZM15.75 17.25H15.7575V17.2575H15.75V17.25ZM15.75 11.25H15.7575V11.2575H15.75V11.25Z"/>
            </svg>
            <div class="server-label">lb-01</div>
        </div>
        
        <!-- Network connections -->
        <svg class="absolute inset-0 w-full h-full" viewBox="0 0 100 100" preserveAspectRatio="none">
            <line class="network-line" x1="20" y1="30" x2="80" y2="40"/>
            <line class="network-line" x1="15" y1="70" x2="85" y2="60"/>
            <line class="network-line" x1="40" y1="20" x2="60" y2="80"/>
            <path class="data-flow" d="M10,50 Q50,20 90,50"/>
            <path class="data-flow" d="M10,30 Q50,80 90,30"/>
        </svg>
        
        <!-- Pulsing nodes -->
        <svg class="absolute inset-0 w-full h-full" viewBox="0 0 100 100" preserveAspectRatio="none">
            <circle class="node" cx="25" cy="25" r="2"/>
            <circle class="node" cx="75" cy="35" r="2"/>
            <circle class="node" cx="35" cy="75" r="2"/>
            <circle class="node" cx="85" cy="65" r="2"/>
            <circle class="node" cx="50" cy="50" r="1.5"/>
        </svg>
    </div>
    
    <div class="hero-content text-center">
        <div class="max-w-md">
            <h1 class="text-5xl font-bold text-primary">Blog</h1>
            <p class="py-6 text-base-content">Thoughts on software engineering, infrastructure, and the future of technology.</p>
        </div>
    </div>
</div>

<div class="mb-8">
    <div class="card bg-base-100 shadow-xl">
        <div class="card-body">
            <h2 class="card-title text-primary">
                <a href="/blog" class="hover:text-primary-focus transition-colors">Recent Posts</a>
            </h2>
            <p class="text-base-content">Latest thoughts and experiments from my software engineering journey.</p>
            <div class="space-y-6">
                <div class="border-l-4 border-primary pl-6 py-4 hover:bg-base-200 transition-colors rounded-r-lg">
                    <h3 class="text-xl font-semibold mb-2">
                        <a href="/blog/so-what-is-a-batch-scheduler-anyway" class="text-primary hover:text-primary-focus transition-colors">
                            So, What Is a Batch Scheduler Anyway?
                        </a>
                    </h3>
                           <p class="text-base-content/70 mb-4">
                               Batch schedulers are the right tool for some workloads, but the wrong default for the interactive dev loop.
                           </p>
                    <div class="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3">
                        <div class="flex flex-wrap items-center gap-x-4 gap-y-1">
                            <span class="text-sm text-base-content/50">November 30, 2026</span>
                            <span class="text-sm text-base-content/50 hidden sm:inline">•</span>
                            <span class="text-sm text-base-content/50">13 min read</span>
                            <span class="text-sm text-base-content/50 hidden sm:inline">•</span>
                            <span class="text-sm text-base-content/50">by Matt Boisvert</span>
                        </div>
                        <div class="flex flex-wrap gap-1">
                            <span class="badge badge-primary badge-sm">EDA</span>
                            <span class="badge badge-accent badge-sm">infrastructure</span>
                        </div>
                    </div>
                </div>
                <div class="border-l-4 border-primary pl-6 py-4 hover:bg-base-200 transition-colors rounded-r-lg">
                    <h3 class="text-xl font-semibold mb-2">
                        <a href="/blog/agents-that-come-to-you" class="text-primary hover:text-primary-focus transition-colors">
                            Agents That Come to You
                        </a>
                    </h3>
                           <p class="text-base-content/70 mb-4">
                               Moving past a blurry, non-deterministic line of Level 2 LLM lane assist and Level 3 agent driving.
                           </p>
                    <div class="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3">
                        <div class="flex flex-wrap items-center gap-x-4 gap-y-1">
                            <span class="text-sm text-base-content/50">November 28, 2026</span>
                            <span class="text-sm text-base-content/50 hidden sm:inline">•</span>
                            <span class="text-sm text-base-content/50">5 min read</span>
                            <span class="text-sm text-base-content/50 hidden sm:inline">•</span>
                            <span class="text-sm text-base-content/50">by Matt Boisvert</span>
                        </div>
                        <div class="flex flex-wrap gap-1">
                            <span class="badge badge-primary badge-sm">agents</span>
                            <span class="badge badge-accent badge-sm">infrastructure</span>
                        </div>
                    </div>
                </div>
                <div class="border-l-4 border-primary pl-6 py-4 hover:bg-base-200 transition-colors rounded-r-lg">
                    <h3 class="text-xl font-semibold mb-2">
                        <a href="/blog/so-what-is-a-build-system-for-anyway" class="text-primary hover:text-primary-focus transition-colors">
                            So, What is a Build System Anyway?
                        </a>
                    </h3>
                           <p class="text-base-content/70 mb-4">
                               An abridged history of build technologies and some interesting challenges in the realm of build systems for hardware design.
                           </p>
                    <div class="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3">
                        <div class="flex flex-wrap items-center gap-x-4 gap-y-1">
                            <span class="text-sm text-base-content/50">July 11, 2026</span>
                            <span class="text-sm text-base-content/50 hidden sm:inline">•</span>
                            <span class="text-sm text-base-content/50">10 min read</span>
                            <span class="text-sm text-base-content/50 hidden sm:inline">•</span>
                            <span class="text-sm text-base-content/50">by Matt Boisvert</span>
                        </div>
                        <div class="flex flex-wrap gap-1">
                            <span class="badge badge-primary badge-sm">EDA</span>
                            <span class="badge badge-accent badge-sm">infrastructure</span>
                        </div>
                    </div>
                </div>
<div class="border-l-4 border-primary pl-6 py-4 hover:bg-base-200 transition-colors rounded-r-lg">
                    <h3 class="text-xl font-semibold mb-2">
                        <a href="/blog/when-simple-pipelines-break-down-ci-cd-at-scale" class="text-primary hover:text-primary-focus transition-colors">
                            When Simple Pipelines Break Down: CI/CD at Scale
                        </a>
                    </h3>
                           <p class="text-base-content/70 mb-4">
                               Exploring some of the unique challenges that arise when scaling CI/CD pipelines — keeping mainline green, managing resources, and maintaining developer flow at high velocity.
                           </p>
                    <div class="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3">
                        <div class="flex flex-wrap items-center gap-x-4 gap-y-1">
                            <span class="text-sm text-base-content/50">March 12, 2026</span>
                            <span class="text-sm text-base-content/50 hidden sm:inline">•</span>
                            <span class="text-sm text-base-content/50">8 min read</span>
                            <span class="text-sm text-base-content/50 hidden sm:inline">•</span>
                            <span class="text-sm text-base-content/50">by Matt Boisvert</span>
                        </div>
                        <div class="flex flex-wrap gap-1">
                            <span class="badge badge-primary badge-sm">infrastructure</span>
                            <span class="badge badge-accent badge-sm">devops</span>
                        </div>
                    </div>
                </div>
                <div class="border-l-4 border-secondary pl-6 py-4 hover:bg-base-200 transition-colors rounded-r-lg">
                    <h3 class="text-xl font-semibold mb-2">
                        <a href="/blog/proprietary-eda-software-is-dead-long-live-proprietary-eda-software" class="text-primary hover:text-primary-focus transition-colors">
                            Proprietary EDA Software is Dead, Long Live Proprietary EDA Software!
                        </a>
                    </h3>
                           <p class="text-base-content/70 mb-4">
                               A look at how the semiconductor industry arrived at hyper-specialized proprietary tooling, and why the AI era may finally be changing that.
                           </p>
                    <div class="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3">
                        <div class="flex flex-wrap items-center gap-x-4 gap-y-1">
                            <span class="text-sm text-base-content/50">February 28, 2026</span>
                            <span class="text-sm text-base-content/50 hidden sm:inline">•</span>
                            <span class="text-sm text-base-content/50">7 min read</span>
                            <span class="text-sm text-base-content/50 hidden sm:inline">•</span>
                            <span class="text-sm text-base-content/50">by Matt Boisvert</span>
                        </div>
                        <div class="flex flex-wrap gap-1">
                            <span class="badge badge-primary badge-sm">EDA</span>
                            <span class="badge badge-accent badge-sm">infrastructure</span>
                        </div>
                    </div>
                </div>
                <div class="border-l-4 border-secondary pl-6 py-4 hover:bg-base-200 transition-colors rounded-r-lg">
                    <h3 class="text-xl font-semibold mb-2">
                        <a href="/blog/the-elusive-infrastructure-metrics" class="text-primary hover:text-primary-focus transition-colors">
                            The Elusive Infrastructure Metrics
                        </a>
                    </h3>
                           <p class="text-base-content/70 mb-4">
                               Exploring the diverse ways of quantifying infrastructure improvements and the complex relationship between management needs and developer experience.
                           </p>
                    <div class="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3">
                        <div class="flex flex-wrap items-center gap-x-4 gap-y-1">
                            <span class="text-sm text-base-content/50">November 16, 2025</span>
                            <span class="text-sm text-base-content/50 hidden sm:inline">•</span>
                            <span class="text-sm text-base-content/50">10 min read</span>
                            <span class="text-sm text-base-content/50 hidden sm:inline">•</span>
                            <span class="text-sm text-base-content/50">by Matt Boisvert</span>
                        </div>
                        <div class="flex flex-wrap gap-1">
                            <span class="badge badge-primary badge-sm">infrastructure</span>
                            <span class="badge badge-accent badge-sm">devops</span>
                        </div>
                    </div>
                </div>
                <div class="border-l-4 border-accent pl-6 py-4 hover:bg-base-200 transition-colors rounded-r-lg">
                    <h3 class="text-xl font-semibold mb-2">
                        <a href="/blog/taxonomize-your-infrastructure" class="text-primary hover:text-primary-focus transition-colors">
                            Taxonomize Your Infrastructure
                        </a>
                    </h3>
                           <p class="text-base-content/70 mb-4">
                               A systematic approach to thinking about infrastructure categorization for better design, maintainability, and longevity.
                           </p>
                    <div class="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3">
                        <div class="flex flex-wrap items-center gap-x-4 gap-y-1">
                            <span class="text-sm text-base-content/50">September 19, 2025</span>
                            <span class="text-sm text-base-content/50 hidden sm:inline">•</span>
                            <span class="text-sm text-base-content/50">8 min read</span>
                            <span class="text-sm text-base-content/50 hidden sm:inline">•</span>
                            <span class="text-sm text-base-content/50">by Matt Boisvert</span>
                        </div>
                        <div class="flex flex-wrap gap-1">
                            <span class="badge badge-primary badge-sm">infrastructure</span>
                            <span class="badge badge-accent badge-sm">devops</span>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>
"""
