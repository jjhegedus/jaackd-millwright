# Millwright (working name)

A free, open robot factory: design it, build it, test it, train it, and run it, with hardware and software parts that are proven to work together.

## Status

**Nothing is built yet.** This README is the first commit.

Right now this repo holds intent and design principles. Serious robotics work starts after I finish some other projects. From here on, everything is published as it's developed, and I push often. What you see is the actual state of the work, including the false starts.

## The idea

Building a robot that actually works means getting a lot of details right: units, frames, limits, how parts fit, and how software and hardware talk to each other. Most of the time those details live in comments, in someone's head, or in a bug you find on the bench.

This system gives those details a home. You describe your robot once, and the tools check it, generate what you need, and show you how everything fits together. That makes it faster to build, easier to understand, and easier to explain to someone else, or to yourself six months from now.

Conformance is built to be easy. Every check stands on its own. Pick the ones that matter to you today and add more when you want them. There's no all-or-nothing certification and no gatekeeper. Your robot either passes a check or it doesn't, and you decide which checks you care about.

No barriers. Just help with what you're already trying to do.

## What it will cover

A set of tools for designing, building, testing, integrating, training, and running robots and robotic hardware and software components:

- **Data models** with full semantic definition: units, reference frames, and what part of the whole each datum describes
- **Interface definitions** for robotic parts: mechanical, electrical, power, and data
- **Conformance points**: atomic, pass/fail tests that are the sole arbiter of conformance
- **Tooling and CI** to keep it all validated, including hardware-in-the-loop test rigs

The baseline is existing standards (SysML v2, OpenUSD, ROS 2/DDS, and others), with additions where they're fragmented or incomplete. Think FACE for robotics, improved in the places where FACE got bogged down.

## Why not just ROS 2?

You don't have to choose. This system uses ROS 2 to run your robot where it makes sense, so you learn ROS 2 either way. What it adds is everything around it: designing your robot, checking that your parts and code actually fit together, and testing before you find out the hard way.

ROS 2 message types tell you whether data can be decoded, not whether it means what the receiver thinks it means. Units, frames, limits, and how physical parts fit are conventions in ROS. Here they're part of the model and checked automatically, and the ROS 2 message definitions are generated from that model.

You're never locked in. The system generates standard artifacts (ROS 2 messages, URDF, launch files), so you can walk away with a working ROS project at any time.

## How it's built

- Built as I need it, driven by the robot I'm actually building. Not ahead of it.
- Robots and interfaces are developed together. Models are versioned as I learn, and early versions are expected to be wrong.
- Formalize late. Things get formal structure once they've stabilized, not before.
- Plain-text, open formats in git, so the work stays readable for decades and can be picked up after a long gap.

## Why it's public

I'll be doing the vast majority of this work anyway. Publishing it costs me little and gives me something interesting to talk about with the small subset of people who care about this topic. Those are the people I want to talk to.

If no one ever uses it, that's fine.

## The deal

There's no one to please here. Take it or leave it.

- You get what I decide to give, when I decide to give it.
- I build features as I need them, not on request.
- Issues may or may not get a response.
- If you want to write some code and submit a pull request, have at it. I'll look at it when I get to it, and I'll merge it if it fits.

If I ever get to the point of selling something, we can talk about support then. Until then, there isn't any.

## Forking

Fork it. If your fork is better, I may join it instead of maintaining this one. If I think I have something better, I'll fork again. That's how this is supposed to work.

## More detail

- [CONFORMANCE.md](CONFORMANCE.md): how conformance works and why the test is the only arbiter
- [GOVERNANCE.md](GOVERNANCE.md): how decisions are made, recorded, and enforced
- [DEPENDENCIES.md](DEPENDENCIES.md): how upstream code is used, forked, and kept current
- [GLOSSARY.md](GLOSSARY.md): terms likely to be unfamiliar or misread

## License

TBD. Tooling, models/specifications, and hardware designs will likely be licensed separately.

## Follow along

[YouTube / articles / books — links TBD]
